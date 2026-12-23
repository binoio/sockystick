#!/bin/zsh
# Validate repository files on macOS or Linux without Xcode.
set -euo pipefail

cd "$(dirname "$0")/.."

for script in Scripts/*.sh; do
    zsh -n "$script"
done
echo "Shell syntax checks passed"

python3 - <<'PY'
import json
import plistlib
import re
import xml.etree.ElementTree as ET
from pathlib import Path

version = Path('VERSION').read_text().strip()
project = Path('Sockystick.xcodeproj/project.pbxproj').read_text()
for setting in ('MARKETING_VERSION', 'CURRENT_PROJECT_VERSION'):
    values = re.findall(rf'\b{setting}\s*=\s*([^;]+);', project)
    assert values and all(value.strip() == version for value in values), (
        f'{setting} must match VERSION ({version})'
    )

for suffix in ('md', 'html'):
    assert Path(f'ReleaseNotes/Sockystick-{version}.{suffix}').is_file(), (
        f'Missing {suffix} release notes for {version}'
    )

for path in (Path('Sockystick/Info.plist'), Path('Sockystick/Sockystick.entitlements')):
    with path.open('rb') as file:
        plistlib.load(file)

for path in Path('Sockystick/Assets.xcassets').rglob('Contents.json'):
    json.loads(path.read_text())

ET.parse('docs/appcast.xml')
print('Version, release notes, property lists, asset catalogs, and appcast checks passed')
PY
