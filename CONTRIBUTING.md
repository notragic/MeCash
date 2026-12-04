# Contributing

Read `AGENTS.md`. MeCash is a quick income/expense recorder. Preserve the installed version's minimal main screen and put currency customization inside Settings. Do not add unrelated product features.

Use Swift 6 and macOS 14+ APIs. Run `./scripts/test.sh` and `./scripts/build-app.sh`. Test only with an isolated `MECASH_DATA_DIR` and a separate preview identifier. Never commit personal ledger files, real financial screenshots, certificates, or credentials.

Translation strings live in `Sources/IncomeLens/Resources/<language>.lproj/Localizable.strings`. Keep the same keys and placeholders in every language. App text is translated; user titles and notes remain unchanged. Preserve Arabic RTL behavior and non-Latin decimal input.

Keep old USD/RUB records readable. Original amounts and stored RUB values must not change during rate refreshes. An unreadable ledger must remain untouched, and failed saves must retain input.
