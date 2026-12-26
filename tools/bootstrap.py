"""Install the three CLI build dependencies on Linux x86_64 in the ignored build tree."""
import hashlib
import io
import platform
from pathlib import Path
from urllib.request import urlopen
import zipfile

FILES = [
    ("rojo-rbx/rojo", "v7.8.1", "rojo-7.8.1-linux-x86_64.zip", "rojo",
     "4d451aa970f3c5f2bd28382fab7998c4e4e15c2090ba5dbd59b807d6eeacd863"),
    ("lune-org/lune", "v0.11.2", "lune-0.11.2-linux-x86_64.zip", "lune",
     "319d7ffaca3a0c18ce3bea918f05a9c4d92baec66b9dde4b497d528bdead6b7e"),
    ("luau-lang/luau", "0.751", "luau-ubuntu.zip", "luau-compile",
     "5078ded062b0fbc9a9250974b4bcaa6cd10886c24ca4cefa75ef6ab6bd4af1e9"),
]
if (platform.system(), platform.machine()) != ("Linux", "x86_64"):
    raise SystemExit("Install Rojo, Lune and Luau for your platform. See README.")
dest = Path(__file__).resolve().parents[1] / "build" / "bin"
dest.mkdir(parents=True, exist_ok=True)
for project, version, archive, name, digest in FILES:
    url = f"https://github.com/{project}/releases/download/{version}/{archive}"
    with urlopen(url, timeout=60) as response:
        payload = response.read()
    if hashlib.sha256(payload).hexdigest() != digest:
        raise SystemExit(f"Checksum failed for {archive}")
    with zipfile.ZipFile(io.BytesIO(payload)) as z:
        binary = z.read(name)
    path = dest / name
    path.write_bytes(binary)
    path.chmod(0o755)
    print("Verified", project, version)
