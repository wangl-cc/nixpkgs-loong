"""Refresh one Hy-MT family's pinned Hugging Face repositories and file hashes."""

import argparse
import base64
import hashlib
import json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import quote
from urllib.request import urlopen


def download(url):
    with urlopen(url, timeout=90) as response:
        return response.read()


def file_hash(file, url):
    if "lfs" in file:
        digest = bytes.fromhex(file["lfs"]["sha256"])
    else:
        data = download(url)
        header = f"blob {len(data)}\0".encode()
        if hashlib.sha1(header + data).hexdigest() != file["blobId"]:
            raise ValueError(f"Git blob mismatch: {url}")
        digest = hashlib.sha256(data).digest()
    return "sha256-" + base64.b64encode(digest).decode()


def pin(repo):
    info = json.loads(download(f"https://huggingface.co/api/models/{repo}?blobs=true"))
    rev = info["sha"]
    gguf = repo.endswith("-GGUF")
    files = {}
    for file in info["siblings"]:
        name = file["rfilename"]
        if gguf:
            if not name.endswith(".gguf"):
                continue
        elif "/" in name or not name.endswith((".safetensors", ".json", ".jinja", ".model", ".py", ".txt")):
            continue
        files[name] = file_hash(file, f"https://huggingface.co/{repo}/resolve/{rev}/{quote(name)}")
    if not files:
        raise ValueError(f"Missing model files: {repo}")
    if not gguf:
        if not {"config.json", "tokenizer.json"} <= files.keys():
            raise ValueError(f"Missing configuration or tokenizer: {repo}")
        if not any(name.endswith(".safetensors") for name in files):
            raise ValueError(f"Missing weights: {repo}")
    return {"repo": repo, "rev": rev, "files": dict(sorted(files.items()))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("family", choices=["hy-mt2", "hy-mt3"])
    family = parser.parse_args().family
    upstream = {"hy-mt2": "Hy-MT2", "hy-mt3": "Hy-MT3"}[family]
    sources = {}
    with ThreadPoolExecutor(max_workers=4) as pool:
        for size in ["1.8B", "7B", "30B-A3B"]:
            base = f"tencent/{upstream}-{size}"
            gguf = [base + "-GGUF"]
            if family == "hy-mt2" and size == "1.8B":
                gguf += [base + "-1.25Bit-GGUF", base + "-2Bit-GGUF"]
            original, fp8, *quants = pool.map(pin, [base, base + "-FP8", *gguf])
            sources[size.lower()] = {
                "safetensors": {"original": original, "fp8": fp8},
                "gguf": quants,
            }
    output = Path(__file__).parent / family / "sources.json"
    output.write_text(json.dumps(sources, indent=2) + "\n")


if __name__ == "__main__":
    main()
