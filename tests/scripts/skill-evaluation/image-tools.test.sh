#!/usr/bin/env bash
# Offline artifact checks for the local eval image (VISION §5).
set -euo pipefail
D="$(cd "$(dirname "$0")/../../../scripts/skill-evaluation" && pwd)"
python3 -I -B - "$D/image-tools.py" <<'PY'
import hashlib
import io
from pathlib import Path
import runpy
import sys
import tarfile
import tempfile
import zipfile

install = runpy.run_path(sys.argv[1])['install_binary']
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    archive = root / 'release.tar.gz'
    with tarfile.open(archive, 'w:gz') as tar:
        for path in ('../escape', 'release/rg'):
            entry = tarfile.TarInfo(path)
            entry.size = 2
            tar.addfile(entry, io.BytesIO(b'rg'))
    wheel = root / 'cli.whl'
    with zipfile.ZipFile(wheel, 'w') as z:
        z.writestr('cli.data/scripts/ast-grep', b'ast-grep')
    raw = root / 'jq-linux-amd64'
    raw.write_bytes(b'jq')
    dest = root / 'bin'
    dest.mkdir()
    for asset, name in ((archive, 'rg'), (wheel, 'ast-grep'), (raw, 'jq')):
        target = dest / name
        try:
            install(asset, '0' * 64, target)
        except ValueError as error:
            assert 'SHA-256' in str(error) and not target.exists()
        else:
            raise AssertionError(f'accepted a bad hash for {name}')
        install(asset, hashlib.sha256(asset.read_bytes()).hexdigest(), target)
        assert target.read_bytes() == name.encode() and target.stat().st_mode & 0o111 == 0o111
    assert not (root / 'escape').exists()
print('image-tools.test.sh: tar, wheel, binary and rejected hashes passed')
PY
