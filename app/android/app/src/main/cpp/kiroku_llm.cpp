// A thin bridge between Kotlin and llama.cpp: load a model, answer a prompt, free it.
#include <jni.h>
#include <android/log.h>
#include <algorithm>
#include <atomic>
#include <string>
#include <vector>
#include "llama.h"

#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, "kiroku", __VA_ARGS__)

namespace {

struct Engine {
    llama_model * model = nullptr;
    llama_context * ctx = nullptr;
    llama_sampler * sampler = nullptr;
    llama_batch_ext * batch = nullptr;
    // Tokens already held in the model's KV cache. A new prompt that starts the
    // same way (our examples) reuses them, so only the new line is read.
    std::vector<llama_token> cached;
    std::atomic<bool> cancel{false};
};

std::string bytes(JNIEnv * env, jbyteArray a) {
    std::string s(env->GetArrayLength(a), '\0');
    env->GetByteArrayRegion(a, 0, (jsize) s.size(), reinterpret_cast<jbyte *>(&s[0]));
    return s;
}

void release(Engine * e) {
    if (!e) return;
    if (e->batch) llama_batch_ext_free(e->batch);
    if (e->sampler) llama_sampler_free(e->sampler);
    if (e->ctx) llama_free(e->ctx);
    if (e->model) llama_model_free(e->model);
    delete e;
}

bool decode(Engine * e, const llama_token * tokens, int n, int pos0) {
    const int step = (int) llama_n_batch(e->ctx);
    for (int from = 0; from < n; from += step) {
        if (e->cancel) return false;
        const int count = std::min(step, n - from);
        llama_batch_ext_clear(e->batch);
        for (int i = 0; i < count; i++) {
            const int32_t idx = llama_batch_ext_add_token(e->batch, 0, tokens[from + i]);
            if (idx < 0) return false;
            const llama_pos pos = pos0 + from + i;
            llama_batch_ext_set_pos(e->batch, idx, &pos);
        }
        if (from + count == n) llama_batch_ext_set_output_logits(e->batch, count - 1, true);
        if (llama_process(e->ctx, LLAMA_PROCESS_TYPE_DECODE, e->batch)) return false;
        e->cached.insert(e->cached.end(), tokens + from, tokens + from + count);
    }
    return true;
}

}  // namespace

extern "C" JNIEXPORT jlong JNICALL
Java_cloud_rahulsharma_kiroku_Llm_open(JNIEnv * env, jobject, jbyteArray path, jint context, jint threads) {
    llama_log_set([](ggml_log_level level, const char * text, void *) {
        if (level == GGML_LOG_LEVEL_ERROR) LOGE("%s", text);
    }, nullptr);
    llama_backend_init();
    auto * e = new Engine();
    llama_model_params mp = llama_model_default_params();
    mp.n_gpu_layers = 0;
    // The engine rearranges the weights for the phone's processor. Mapping the file
    // as well would keep the model in memory twice: 2.4 GB at the peak, not 1.5.
    mp.load_mode = LLAMA_LOAD_MODE_NONE;
    e->model = llama_model_load_from_file(bytes(env, path).c_str(), mp);
    if (!e->model) { release(e); return 0; }
    llama_context_params cp = llama_context_default_params();
    cp.n_ctx = context;
    cp.n_batch = 256;
    // Store the KV cache in 8 bits instead of 16: 102 MB, not 192, at the same speed.
    cp.type_k = GGML_TYPE_Q8_0;
    cp.type_v = GGML_TYPE_Q8_0;
    cp.flash_attn_type = LLAMA_FLASH_ATTN_TYPE_ENABLED;  // 8-bit values need it
    cp.n_threads = threads;
    cp.n_threads_batch = threads;
    e->ctx = llama_init_from_model(e->model, cp);
    if (!e->ctx) { release(e); return 0; }
    e->batch = llama_batch_ext_init(e->ctx);
    e->sampler = llama_sampler_chain_init(llama_sampler_chain_default_params());
    llama_sampler_chain_add(e->sampler, llama_sampler_init_greedy());
    return reinterpret_cast<jlong>(e);
}

// Returns the answer as UTF-8 bytes, or null if it failed, was cancelled or did not fit.
extern "C" JNIEXPORT jbyteArray JNICALL
Java_cloud_rahulsharma_kiroku_Llm_answer(JNIEnv * env, jobject, jlong handle, jbyteArray prompt, jint maxTokens, jbyteArray stopText) {
    auto * e = reinterpret_cast<Engine *>(handle);
    e->cancel = false;
    const llama_vocab * vocab = llama_model_get_vocab(e->model);
    const std::string text = bytes(env, prompt), stop = bytes(env, stopText);

    const int need = -llama_tokenize(vocab, text.c_str(), (int) text.size(), nullptr, 0, true, true);
    if (need <= 0 || need + maxTokens > (int) llama_n_ctx(e->ctx)) return nullptr;
    std::vector<llama_token> tokens(need);
    if (llama_tokenize(vocab, text.c_str(), (int) text.size(), tokens.data(), need, true, true) < 0) return nullptr;

    // Keep the shared beginning, always re-reading at least the last token.
    size_t same = 0;
    while (same < e->cached.size() && same + 1 < tokens.size() && e->cached[same] == tokens[same]) same++;
    if (!llama_memory_seq_rm(llama_get_memory(e->ctx), 0, (llama_pos) same, -1)) {
        llama_memory_clear(llama_get_memory(e->ctx), true);
        same = 0;
    }
    e->cached.resize(same);
    if (!decode(e, tokens.data() + same, (int) (tokens.size() - same), (int) same)) return nullptr;

    std::string out;
    for (int i = 0; i < maxTokens; i++) {
        const llama_token next = llama_sampler_sample(e->sampler, e->ctx, -1);
        if (llama_vocab_is_eog(vocab, next)) break;
        char piece[256];
        const int n = llama_token_to_piece(vocab, next, piece, sizeof(piece), 0, false);
        if (n < 0) return nullptr;
        out.append(piece, n);
        const size_t at = stop.empty() ? std::string::npos : out.find(stop);
        if (at != std::string::npos) { out.resize(at); break; }
        if (!decode(e, &next, 1, (int) e->cached.size())) return nullptr;
    }
    jbyteArray result = env->NewByteArray((jsize) out.size());
    env->SetByteArrayRegion(result, 0, (jsize) out.size(), reinterpret_cast<const jbyte *>(out.data()));
    return result;
}

extern "C" JNIEXPORT void JNICALL
Java_cloud_rahulsharma_kiroku_Llm_cancel(JNIEnv *, jobject, jlong handle) {
    reinterpret_cast<Engine *>(handle)->cancel = true;
}

extern "C" JNIEXPORT void JNICALL
Java_cloud_rahulsharma_kiroku_Llm_close(JNIEnv *, jobject, jlong handle) {
    release(reinterpret_cast<Engine *>(handle));
}
