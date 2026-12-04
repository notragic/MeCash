# MeCash

[English](../README.md) · [Русский](README.ru.md)

**打开，输入金额，按回车，完成。**

原生 macOS 收支记录应用。首页保持简洁：金额、收入或支出、两个货币按钮、可选名称、保存按钮和一行汇率。历史记录和月度图表单独显示。所有账本数据仅保存在您的 Mac 上，无需账户或订阅。

**[下载 macOS 测试版](https://github.com/notragic/MeCash/releases/tag/v2.0.0-beta.1)** · macOS 14+ · Apple Silicon

## 界面

以下为原始版本截图，使用虚构交易数据。当前测试版已移除截图中显示的标签。

| 浅色 | 深色 |
| --- | --- |
| ![金额输入 — 浅色](images/01-main-light.png) | ![金额输入 — 深色](images/01-main-dark.png) |
| ![月度图表 — 浅色](images/02-analytics-light.png) | ![月度图表 — 深色](images/02-analytics-dark.png) |
| ![历史记录 — 浅色](images/03-history-light.png) | ![历史记录 — 深色](images/03-history-dark.png) |

界面支持英语、俄语、简体中文、西班牙语、印地语、阿拉伯语、葡萄牙语、法语、德语和日语。货币随语言预设：中文使用 CNY，并显示 USD 对 CNY 的汇率；英文使用 USD，并显示 EUR 对 USD 的汇率。其他语言的默认值请参阅 [完整列表](../README.md#language-presets)。

汇率在后台自动更新。首页没有刷新按钮或额外的汇率菜单。若预设不适合您，可在设置中直接修改货币。汇率来自俄罗斯中央银行，属于官方每日汇率，而非实时市场报价。

需要 macOS 14 或更高版本。当前构建适用于 Apple Silicon。源代码构建需要 Swift 6 / Xcode；打包还需要 Python 3。

```sh
swift build
swift run MeCash
./scripts/test.sh
./scripts/build-app.sh
```

账本路径为 `~/Library/Application Support/MeCash/ledger.json`。升级前请在关闭应用后备份数据。应用保留原始金额与货币，以及记录时的卢布折算金额；跨币种统计使用最新缓存汇率。添加新货币后，不要降级到只支持 USD/RUB 的旧版本。

已发布的测试版采用临时签名，尚未通过 Apple 公证；macOS 可能显示警告或阻止启动。面向广泛分发时，应使用 Developer ID 签名并完成 Apple 公证，详见 [发布说明](RELEASING.md)。源代码采用 [MIT 许可证](../LICENSE)。

作者：**notragic**。关注新项目与更新：[Telegram](https://t.me/notragic) · [Instagram](https://www.instagram.com/notragic_/)。
