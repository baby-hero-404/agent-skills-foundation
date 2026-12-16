"""Opt-in local eval image only (VISION §5); not a managed host install (D21/D26)."""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tarfile
from tempfile import TemporaryDirectory
from urllib.request import urlopen
import zipfile

# Do not silently expand the exception when a new tool enters the catalog.
TOOLS = ('rg', 'fd', 'jq', 'uv', 'ast-grep', 'gitleaks', 'agent-browser')
# Browser runtime measured separately in docs/research/agent-browser-telemetry.md.
CHROME = '159.0.8154.59'
CHROME_SHA256 = '90a50ae501264dcba9ebacf3986475a8ca4fc42c455d06e431da85bea4cca423'
CHROME_BIN = '/opt/chrome-linux64/chrome'


def asset_url(tool: dict, asset: str) -> str:
    source = tool['source']
    if source['kind'] == 'github-release':
        return f"https://github.com/{source['repo']}/releases/download/{source['tag']}/{asset}"
    if source['kind'] == 'pypi':
        with urlopen(f"https://pypi.org/pypi/{source['package']}/{tool['version']}/json", timeout=30) as response:
            for item in json.load(response)['urls']:
                if item['filename'] == asset and item['url'].startswith('https://files.pythonhosted.org/'):
                    return item['url']
    raise ValueError(f'No release URL for {asset}')


def download(url: str, path: Path) -> None:
    print(f'Fetching {path.name}', flush=True)
    with urlopen(url, timeout=120) as response, path.open('wb') as out:
        shutil.copyfileobj(response, out)


def verify(path: Path, expected: str) -> None:
    with path.open('rb') as file:
        actual = hashlib.file_digest(file, 'sha256').hexdigest()
    if actual != expected:
        raise ValueError(f'{path.name}: SHA-256 {actual}, expected {expected}')


def install_binary(asset: Path, digest: str, target: Path) -> None:
    verify(asset, digest)
    # Only copy the requested executable, not archive paths, symlinks or other CLIs.
    if asset.name.endswith('.tar.gz'):
        with tarfile.open(asset, 'r:gz') as tar:
            member, = (m for m in tar if m.isfile() and Path(m.name).name == target.name)
            with tar.extractfile(member) as src, target.open('wb') as out:
                shutil.copyfileobj(src, out)
    elif asset.suffix == '.whl':
        with zipfile.ZipFile(asset) as wheel:
            member, = (n for n in wheel.namelist() if n.endswith(f'.data/scripts/{target.name}'))
            with wheel.open(member) as src, target.open('wb') as out:
                shutil.copyfileobj(src, out)
    else:
        shutil.move(asset, target)
    target.chmod(0o755)


def install(tools: dict, tmp: Path) -> None:
    for name in TOOLS:
        tool = tools[name]
        pin = tool['platforms']['linux-x86_64']
        asset = tmp / pin['asset']
        download(asset_url(tool, asset.name), asset)
        directory = Path('/opt' if name == 'agent-browser' else '/usr/local/bin')
        install_binary(asset, pin['sha256'], directory / name)

    chrome = tmp / 'chrome-linux64.zip'
    download(f'https://storage.googleapis.com/chrome-for-testing-public/{CHROME}/linux64/{chrome.name}', chrome)
    verify(chrome, CHROME_SHA256)
    subprocess.run(['unzip', '-q', str(chrome), '-d', '/opt'], check=True)
    # Apply the settings before daemon startup, including when the caller clears the environment.
    launcher = Path('/usr/local/bin/agent-browser')
    launcher.write_text(f'''#!/bin/sh
export AGENT_BROWSER_NO_VERSION_CHECK=1 CHROME_HEADLESS=1
export AGENT_BROWSER_EXECUTABLE_PATH={CHROME_BIN}
export AGENT_BROWSER_ARGS="--disable-features=Translate,NetworkTimeServiceQuerying,AimEnabled,AimServerRequestOnStartupEnabled,AimServerEligibilityEnabled,PreconnectToSearch,--component-updater=disable-pings${{AGENT_BROWSER_ARGS:+,$AGENT_BROWSER_ARGS}}"
exec /opt/agent-browser "$@"
''')
    launcher.chmod(0o755)


def check(tools: dict) -> None:
    versions = {name: tools[name]['version'] for name in TOOLS}
    versions[CHROME_BIN] = CHROME
    for name, expected in versions.items():
        flag = 'version' if name == 'gitleaks' else '--version'
        output = subprocess.check_output([name, flag], text=True, timeout=15).splitlines()[0]
        if not re.search(rf'(?<![\d.]){re.escape(expected)}(?![\d.])', output):
            raise ValueError(f'{name}: expected {expected}, got {output}')
        print(f'{name}: {output}', flush=True)

    browser = ['agent-browser', '--session', 'image-check']
    try:
        subprocess.run([*browser, 'open', 'data:text/html,<button>EvalProbe</button>'], check=True, timeout=45)
        snapshot = subprocess.check_output([*browser, 'snapshot', '-i'], text=True, timeout=20)
        if 'EvalProbe' not in snapshot:
            raise ValueError(f'Chrome did not render the offline probe: {snapshot}')
    finally:
        subprocess.run([*browser, 'close'], check=True, timeout=15)


if __name__ == '__main__':
    catalog = json.loads(Path(__file__).with_name('catalog.json').read_text())['tools']
    if sys.argv[1:] == ['install']:
        with TemporaryDirectory() as work:
            install(catalog, Path(work))
    elif sys.argv[1:] == ['check']:
        check(catalog)
    else:
        sys.exit('Usage inside the eval image: image-tools.py install|check')
