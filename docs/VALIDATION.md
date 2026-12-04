# Local validation — 2026-12-04

Apple Silicon (arm64), Apple Swift 6.3.3, macOS Command Line Tools.

- The minimal main screen was compared directly with /Applications/MeCash.app: amount size, spacing, two currency segments, optional title, save, and one plain rate line match the installed baseline.
- Visually verified language presets without manual currency configuration: Russian USD/RUB, English USD/EUR with EUR→USD, and Chinese USD/CNY with CNY selected and USD→CNY shown.
- Live rate refresh succeeded in the packaged app (official date 2026-12-04).
- 10 isolated tests passed for legacy data, persistence errors, rate parsing, input normalization, localization resources, language selection, and language currency profiles.
- Product source and demo generation contain no daily-quest or category/tag features. Existing unrelated user files are not touched.
- Latest presentation-only changes: empty caret remains centered, with an opaque placeholder below the native field editor and fixed centered alignment throughout typing, light-mode amount color is #404040, and Settings has five directly accessible rows with spacing and no descriptions/disclosures. The app was rebuilt successfully; the full test suite was not rerun for these cosmetic changes.

Remote validation: [GitHub Actions run 3](https://github.com/notragic/MeCash/actions/runs/47238621327) completed successfully for commit `f2e3d27`: tests, release packaging, and artifact upload. The test script was corrected for macOS Bash's empty-array behavior.

Limits: Developer ID signing/notarization and Intel builds have not been performed. The Mac has no valid code-signing identity. Translations can still benefit from native-speaker review.

Focused regression check: entered `1`, then `2345` without another click. The value became `12345` and accessibility focus stayed on the amount field. Alignment is constant; the zero is a fixed opaque layer below the native field editor. No full-suite rerun was performed for this presentation fix.
