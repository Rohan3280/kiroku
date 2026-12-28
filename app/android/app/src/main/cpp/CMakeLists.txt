cmake_minimum_required(VERSION 3.22.1)
# Flutter asks for a debug build here, and an unoptimised engine is unusably slow.
set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
project(kiroku_llm LANGUAGES C CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON OFF CACHE BOOL "" FORCE)
set(LLAMA_OPENSSL OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE OFF CACHE BOOL "" FORCE)
if(ANDROID_ABI STREQUAL "arm64-v8a")
    # Dot-product instructions: every 64-bit Arm phone core since about 2018.
    set(GGML_CPU_ARM_ARCH "armv8.2-a+dotprod+fp16" CACHE STRING "" FORCE)
else()
    # Only the emulator on a PC uses this build.
    foreach(feature SSE42 AVX AVX2 FMA F16C BMI2)
        set(GGML_${feature} ON CACHE BOOL "" FORCE)
    endforeach()
endif()
# No folder names from the build computer inside the app.
get_filename_component(repo ${CMAKE_CURRENT_LIST_DIR}/../../../../../.. ABSOLUTE)
add_compile_options(-ffile-prefix-map=${repo}/=)
add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/../../../../../../third_party/llama.cpp llama EXCLUDE_FROM_ALL)

add_library(kiroku_llm SHARED kiroku_llm.cpp)
target_link_libraries(kiroku_llm PRIVATE llama log)
