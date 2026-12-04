# GitHub publishing

The project is prepared locally. No repository has been created remotely, and no public release has been published.

Suggested repository name: `MeCash`

Suggested description: `A small native macOS app for income and expenses. Local storage, 10 languages, minimal entry, and automatic daily exchange rates.`

Suggested topics: `macos`, `swift`, `swiftui`, `personal-finance`, `expense-tracker`, `local-first`.

Use GitHub Desktop to add this existing local repository, review the files, make your initial commit, and select Publish repository. You do not need to create an empty repository on the website first. You can also use Git directly. Choose your own Git author identity; none is invented by the project.

Include `Sources/`, `Assets/`, `Tests/`, `scripts/`, `.github/`, `Package.swift`, `VERSION`, documentation, `.gitignore`, and `LICENSE`. Exclude `.build`, `dist`, generated app bundles, credentials, backups, user preferences, and any actual `ledger.json` files. The source archive is already clean; the installed app and your data backup are not part of it.

The CI workflow builds and tests the project; its remote run can only be verified after pushing. The prepared local application archive is ad-hoc signed, not notarized. Follow `RELEASING.md` before calling a binary release ready for general distribution.

English is the default README; Russian and Simplified Chinese pages are linked. The interface contains initial translations for all 10 languages. Native-speaker review is welcome, especially for Hindi, Arabic, and longer labels.

[First-time publishing guide in Russian](PUBLISHING.ru.md).
