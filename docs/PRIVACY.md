# Privacy

Ledger entries, titles, and notes are stored locally under Application Support. Settings use macOS UserDefaults. No account, analytics SDK, advertising SDK, sync server, or telemetry is present.

The app requests `https://www.cbr.ru/scripts/XML_daily.asp` to refresh exchange rates. No ledger contents, transaction amounts, titles, language setting, selected currencies, or user identifier are attached to the request. The provider receives normal connection information, including the network IP address. All supported rates are fetched together.

Data is not encrypted by the app; it has the protection of the macOS account and disk settings. Backups can contain personal financial data. Source releases, packaged app archives, tests, and CI artifacts must contain no personal ledger or preferences files. Synthetic preview data is generated separately.

Settings contain optional links to the author’s Telegram and Instagram profiles. They open in the system browser only when clicked. The app does not load embeds, send ledger data to these services, or make social-network requests in the background.
