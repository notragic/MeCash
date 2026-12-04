# Continue with Codex

Open this folder and have Codex read `AGENTS.md`, `README.md`, and the relevant source first.

The product is the installed MeCash 1.0 flow: open, enter an amount, press Return, close. The main screen has only the original controls and one quiet plain-text rate. Currency pairs follow language presets; customization stays in Settings. Do not add unrelated features or extra main-screen controls.

Keep data local and test only in an isolated preview. Preserve old records, never invent a missing rate, never overwrite a damaged ledger, and clear input only after a successful save.

Before finishing, run `./scripts/test.sh` and `./scripts/build-app.sh`, check the packaged UI against the installed baseline, and update validation notes honestly. Publish only when the user asks to publish.
