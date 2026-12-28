"""Fetch the first 50 Japanese test clips of FLEURS (CC BY 4.0) without the full 449 MB file."""
import tarfile, urllib.request, pathlib, csv, io, json
B = "https://huggingface.co/datasets/google/fleurs/resolve/main/data/ja_jp/"
out = pathlib.Path(__file__).parent / "fleurs"; out.mkdir(exist_ok=True)
tsv = urllib.request.urlopen(B + "test.tsv").read().decode("utf8")
truth = {r[1]: r[2] for r in csv.reader(io.StringIO(tsv), delimiter="\t", quoting=csv.QUOTE_NONE)}
got = {}
with tarfile.open(fileobj=urllib.request.urlopen(B + "audio/test.tar.gz"), mode="r|gz") as t:
    for m in t:
        n = pathlib.PurePosixPath(m.name).name
        if m.isfile() and n.endswith(".wav") and n in truth:
            (out / n).write_bytes(t.extractfile(m).read()); got[n] = truth[n]
            if len(got) == 50: break
json.dump(got, open(out / "truth.json", "w", encoding="utf8"), ensure_ascii=False, indent=1)
print(len(got), "clips")
