"""Assert the native-only rebuild preserved every existing Flutter asset/library."""
import hashlib
import json
import sys
import zipfile
from pathlib import Path


def payload(path):
    with zipfile.ZipFile(path) as apk:
        return {
            name: hashlib.sha256(apk.read(name)).hexdigest()
            for name in apk.namelist()
            if name.startswith("assets/flutter_assets/")
            or (name.startswith("lib/") and name.endswith(".so"))
        }


original, rebuilt = map(payload, sys.argv[1:3])
if not original or original != rebuilt:
    raise SystemExit("Flutter payload mismatch: selective build must reuse CI #142")
out = Path("build/pr14-api33")
out.mkdir(parents=True, exist_ok=True)
(out / "reused-flutter-payload.json").write_text(json.dumps(original, indent=2))
print(f"Verified {len(original)} unchanged Flutter assets/native libraries")
