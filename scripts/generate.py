"""Build the bundled search data from the original Omarchy catalog and CLDR."""
import hashlib
import io
import json
from pathlib import Path
import tarfile
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
VERSION = "49.1.0"
ARCHIVES = {
    "annotations": "35c835ec1d78a1ce261f0a9bccb599776e2809152ec61a2ac94655f4e9392682",
    "annotations-derived": "33b4490826f0cb6590dd1e7f15ec34982750869460e5fae08684e9179564147c",
}


def load_cldr():
    locales = {"en": {}, "es": {}}
    for kind, digest in ARCHIVES.items():
        name = f"cldr-{kind}-full"
        url = f"https://registry.npmjs.org/{name}/-/{name}-{VERSION}.tgz"
        with urllib.request.urlopen(url, timeout=60) as response:
            data = response.read()
        if hashlib.sha256(data).hexdigest() != digest:
            raise ValueError(f"Unexpected checksum for {name}")
        with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
            group = "annotations" if kind == "annotations" else "annotationsDerived"
            for lang, entries in locales.items():
                path = f"package/{group}/{lang}/annotations.json"
                annotations = json.load(archive.extractfile(path))[group]["annotations"]
                for emoji, entry in annotations.items():
                    entries[emoji.replace("\ufe0f", "")] = entry
            license_text = archive.extractfile("package/LICENSE").read()
    return locales, license_text


def main():
    locales, license_text = load_cldr()
    rows = []
    for item in json.loads((ROOT / "scripts/omarchy.json").read_text()):
        key = item["e"].replace("\ufe0f", "")
        en, es = (locales[lang][key] for lang in ("en", "es"))
        keywords = item["k"].split() + en.get("default", []) + es.get("default", [])
        row = {"e": item["e"], "name": en["tts"][0], "es": es["tts"][0],
               "keywords": list(dict.fromkeys(keywords))}
        rows.append(json.dumps(row, ensure_ascii=False, separators=(",", ":")))
    (ROOT / "UNICODE-LICENSE.txt").write_bytes(license_text)
    (ROOT / "emojis.json").write_text("[\n" + ",\n".join(rows) + "\n]\n")


if __name__ == "__main__":
    main()
