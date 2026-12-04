# Building a release

1. Update `VERSION` and `CHANGELOG.md`.
2. Run `./scripts/test.sh` and `./scripts/build-app.sh` on macOS with Swift 6.
3. Test the `.app` from a different directory so resource lookup does not depend on `.build`.
4. Exercise English, Russian, Simplified Chinese, and Arabic; check settings, entry, history, charts, offline states, and a copy of legacy data.
5. The script builds the host architecture. An Apple Silicon build must be labeled `arm64`; do not advertise Intel/universal compatibility without building and testing it.

## Developer ID signing and notarization

Default builds are ad-hoc signed for local testing. They are not Apple-notarized and can be blocked by Gatekeeper on another Mac. Do not distribute instructions that disable Gatekeeper or require `sudo` to remove quarantine.

For direct public binary distribution, use a Developer ID Application certificate that belongs to the publisher, and notarize with Apple. Credentials and private keys must stay outside the repository. The following commands are for the publisher to run after configuring their own identity and a notarytool keychain profile:

```sh
CODE_SIGN_IDENTITY='Developer ID Application: YOUR NAME (TEAMID)' ./scripts/build-app.sh
xcrun notarytool submit dist/MeCash-2.0.0-arm64.zip --keychain-profile MeCash-notary --wait
xcrun stapler staple dist/MeCash.app
xcrun stapler validate dist/MeCash.app
spctl --assess --type execute --verbose dist/MeCash.app
ditto -c -k --sequesterRsrc --keepParent dist/MeCash.app dist/MeCash-2.0.0-arm64.zip
shasum -a 256 dist/MeCash-2.0.0-arm64.zip
```

Use the actual version/architecture in filenames. Recreate the ZIP after stapling. The notary submission uploads the binary to Apple; the build scripts do not do this automatically. Apple's current [notarization documentation](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution) is the authoritative reference.

Upload a reviewed source tree to GitHub. Put the application ZIP and its checksum in a GitHub Release, not in Git history. Describe the minimum macOS version, architecture, signing/notarization status, upgrade backup instructions, currency valuation behavior, and the difference between official daily rates and real-time quotes.

## Isolated preview

```sh
python3 scripts/seed-demo.py dist/PreviewData
MECASH_PREVIEW=1 ./scripts/build-app.sh
```

Launch `dist/MeCash Preview.app` in Finder. Its launcher sets a separate data directory (`dist/PreviewData/MeCash`) and uses the `com.local.MeCash.Preview` preferences domain. Keep the app beside `PreviewData`. The preview contains synthetic entries and synthetic cached rates; it does not include or modify your real ledger. It fetches real rates when the network is available.
