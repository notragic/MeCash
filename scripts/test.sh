#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Some Command Line Tools installations do not add their Swift Testing framework
# and its companion library to SwiftPM's default search paths.
developer_dir="$(xcode-select -p)"
frameworks="$developer_dir/Library/Developer/Frameworks"
args=(--enable-swift-testing --disable-xctest)
if [[ -d "$frameworks/Testing.framework" ]]; then
  args+=(-Xswiftc -F -Xswiftc "$frameworks" -Xlinker -rpath -Xlinker "$frameworks"
         -Xlinker -rpath -Xlinker "$developer_dir/Library/Developer/usr/lib")
fi
swift test "${args[@]}" "$@"
