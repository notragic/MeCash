# MeCash

![MeCash](docs/images/cover.png)

[Русский](docs/README.ru.md) · [简体中文](docs/README.zh-Hans.md)

**Open. Enter an amount. Press Return. Done.**

A small native macOS app for income and expenses. A clean entry screen, local storage, and monthly charts. No account or subscription.

**[Download the macOS beta](https://github.com/notragic/MeCash/releases/tag/v2.0.0-beta.1)** · macOS 14+ · Apple Silicon

By [notragic](https://t.me/notragic) · [Telegram](https://t.me/notragic) · [Instagram](https://www.instagram.com/notragic_/)

## Interface

Original release screenshots with demo data. Tags visible in these images have been removed from the current beta.

| Light | Dark |
| --- | --- |
| ![Entry — light](docs/images/01-main-light.png) | ![Entry — dark](docs/images/01-main-dark.png) |
| ![Monthly charts — light](docs/images/02-analytics-light.png) | ![Monthly charts — dark](docs/images/02-analytics-dark.png) |
| ![History — light](docs/images/03-history-light.png) | ![History — dark](docs/images/03-history-dark.png) |

## Designed for macOS. Ready to make your own.

Designed specifically for macOS, with design direction by a professional designer with **18 years of experience**. Native SwiftUI controls, keyboard-first entry, and a focused interface keep the app at home on the Mac.

MeCash is also a starting point for your own vibe-coded app: a small Swift codebase, no external package dependencies, an MIT license, and a [guide for continuing with Codex](VIBECODE.md). Start with a working app and adapt it to your needs.

## Features

- Fast entry with Return or ⌘Return. Titles are optional; expense tracking can be enabled in Settings.
- Separate history and monthly charts, light and dark themes.
- 10 languages: English, Russian, Simplified Chinese, Spanish, Hindi, Arabic, Portuguese, French, German, Japanese.
- Currency presets follow the interface language. The main screen always offers just two currencies. Customize the pair in Settings.
- Official daily rates update in the background on launch, on returning to the app when the cache is older than 15 minutes, and every 15 active minutes. No refresh button or extra controls on the main screen.
- Local JSON storage, atomic writes, protection against overwriting unreadable files, and a previous-file backup.

## Language presets

| Language | Home currency | Rate shown | Default income |
| --- | --- | --- | --- |
| English | USD | EUR → USD | USD |
| Russian | RUB | USD → RUB | USD |
| Simplified Chinese | CNY | USD → CNY | CNY |
| Spanish, French, German | EUR | USD → EUR | EUR |
| Hindi | INR | USD → INR | INR |
| Arabic | AED | USD → AED | AED |
| Portuguese | BRL | USD → BRL | BRL |
| Japanese | JPY | USD → JPY | JPY |

A language cannot identify everyone's country. These are presets; change the pair in Settings if another currency fits you better. Manual overrides remain in effect when changing language. Select **Automatic** to return to language-based defaults. Available settings currencies: USD, EUR, RUB, GBP, CNY, INR, BRL, JPY, AUD, CAD, CHF, KRW, KZT, TRY, AED.

## Build and run

macOS 14+, Swift 6 / Xcode or compatible Command Line Tools. Python 3 is used by the packaging scripts. The prepared application archive is for Apple Silicon; Intel builds have not been tested.

```sh
swift build
swift run MeCash
./scripts/test.sh
./scripts/build-app.sh
```

Open `Package.swift` in Xcode if preferred. No external Swift packages, API keys, or accounts are required. The packaging script creates `dist/MeCash.app` and a versioned ZIP. It does not install or publish them.

## Rates and your data

Rates come from the [Bank of Russia's daily XML feed](https://www.cbr.ru/development/SXML/). They are official daily rates, not live market quotes or a bank's retail prices. The last valid rates remain cached offline; a first connection is needed before saving in a foreign currency with no cached rate.

Each entry preserves its original amount, currency, and the RUB equivalent fixed when entered. RUB is an internal pivot. Reporting in the entry's original currency uses its original amount; other reporting currencies convert the stored RUB amount using the latest available rate. Cross-currency totals can change with rates, but the original records never change during a refresh.

The ledger is `~/Library/Application Support/MeCash/ledger.json`. Before each successful write, the previous readable file is retained as `ledger.json.backup`. Keep a separate backup before upgrading. Old USD/RUB entries and notes remain readable. Do not downgrade to older two-currency builds after recording other currencies.

For isolated development, set `MECASH_DATA_DIR=/absolute/path`; the ledger will be placed in `<path>/MeCash/`. Preview bundles use a separate preferences identifier too. See [release and preview instructions](docs/RELEASING.md), [privacy](docs/PRIVACY.md), and [validation](docs/VALIDATION.md).

GitHub Actions runs tests and packages an ad-hoc-signed build, without publishing a release. The downloadable public beta is ad-hoc signed and not notarized by Apple; macOS may warn about or block it. For general distribution, use Developer ID signing and Apple notarization. See [publishing](docs/PUBLISHING.md).

## License

[MIT](LICENSE). Built with SwiftUI, AppKit, Foundation, and Swift Charts.

## Author

Made by **notragic**. Follow new projects and updates on [Telegram](https://t.me/notragic) or [Instagram](https://www.instagram.com/notragic_/).
