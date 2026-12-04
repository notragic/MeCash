# MeCash product constraints

Use the installed MeCash 1.0 interface as the product baseline. This is only an income/expense recorder with history and monthly charts.

Keep the main entry screen minimal: the original centered 72-point amount, income/expense control when enabled, exactly two short currency segments, optional title, save button, and one quiet plain-text exchange-rate line. Do not add a refresh button, rate menus, metadata, extra statuses, categories, habits, daily quests, or tags to the main flow.

All currency customization belongs in the Settings. Language presets are in CurrencyPreferences.swift. English uses USD/EUR with EUR→USD shown; other languages show USD→their local preset. Preserve the Russian USD-income/RUB-expense defaults of the installed app. Respect explicit manual overrides.

Do not test against real data or replace /Applications/MeCash.app. Use a separate preview identifier and MECASH_DATA_DIR. Preserve existing ledger amounts and notes, leave unrelated existing files untouched, and never overwrite an unreadable ledger.

Run scripts/build-app.sh after implementation changes. Run relevant tests for logic changes; do not rerun the full suite for small presentation-only changes. Keep translation keys and format placeholders aligned across all 10 languages. Do not add product features without a user request. Do not publish remotely unless the user asks to publish.

Settings should show the language, expense switch, appearance, and two currency choices directly, with generous spacing. No disclosure groups, explanatory paragraphs, or default-income row. In light mode use a dark gray amount, and keep the empty caret centered through the placeholder zero. Draw the opaque placeholder below the field editor, and do not change text alignment when the first digit is entered.
