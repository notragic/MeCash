#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(cat VERSION)"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Invalid VERSION" >&2; exit 1; }
swift build --configuration release "$@"
bin_dir="$(swift build --configuration release --show-bin-path "$@")"
app_name="MeCash"
bundle_id="com.local.MeCash"
if [[ "${MECASH_PREVIEW:-0}" == 1 ]]; then
  app_name="${MECASH_PREVIEW_NAME:-MeCash Preview}"
  bundle_id="${MECASH_PREVIEW_ID:-com.local.MeCash.Preview}"
fi
output_dir="${MECASH_OUTPUT_DIR:-$PWD/dist}"
app="$output_dir/$app_name.app"
# Only this script's generated bundle is replaced; no installed app or user data is touched.
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin_dir/MeCash" "$app/Contents/MacOS/MeCash"
cp -R "$bin_dir/MeCash_MeCash.bundle" "$app/Contents/Resources/"
cp Assets/AppIcon.icns "$app/Contents/Resources/"
python3 - "$app" "$version" "$bundle_id" "$app_name" <<'PY'
import sys, plistlib, os
from pathlib import Path
app, version, bundle_id, name = sys.argv[1:]
info = dict(CFBundleName=name, CFBundleDisplayName=name, CFBundleIdentifier=bundle_id,
 CFBundleExecutable='MeCash', CFBundleShortVersionString=version, CFBundleVersion=version,
 CFBundlePackageType='APPL', CFBundleIconFile='AppIcon', CFBundleDevelopmentRegion='en',
 CFBundleLocalizations=['en','ru','zh-Hans','es','hi','ar','pt','fr','de','ja'],
 LSMinimumSystemVersion='14.0', NSHighResolutionCapable=True)
if os.environ.get('MECASH_PREVIEW') == '1':
 info['CFBundleExecutable']='PreviewLauncher'
 launcher=Path(app)/'Contents/MacOS/PreviewLauncher'
 launcher.write_text('''#!/bin/sh
set -eu
DEMO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)"
export MECASH_DATA_DIR="$DEMO_ROOT/PreviewData"
export MECASH_DEMO_MODE=1
exec "$(dirname -- "$0")/MeCash" -expensesEnabled YES
''')
 launcher.chmod(0o755)
(Path(app)/'Contents/Info.plist').write_bytes(plistlib.dumps(info))
PY
if [[ -n "${CODE_SIGN_IDENTITY:-}" ]]; then
  codesign --force --deep --options runtime --timestamp --sign "$CODE_SIGN_IDENTITY" "$app"
else
  codesign --force --deep --sign - "$app"
fi
codesign --verify --deep --strict "$app"
if [[ "${MECASH_PREVIEW:-0}" != 1 ]]; then
  arch="$(uname -m)"
  ditto -c -k --sequesterRsrc --keepParent "$app" "$output_dir/MeCash-$version-$arch.zip"
fi
printf 'Built: %s\n' "$app"
