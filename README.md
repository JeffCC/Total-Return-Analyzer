# 台股總報酬比較（即時查詢版）

查詢當下才下載「目標標的」指定區間的股價與除權息資料，無需預先批次抓取，並自動記錄查詢歷史。

## 啟動

- **Windows**：雙擊 `start_Total-Return-Analyzer.bat`
- **Mac**：雙擊 `start_Total-Return-Analyzer.command`
  （第一次使用先在終端機執行 `chmod +x start_Total-Return-Analyzer.command`，然後對檔案按右鍵 → 打開 → 打開 繞過 Gatekeeper。之後就可直接雙擊。）
- **命令列**：

  ```bash
  python server.py
  ```

會自動開啟 http://localhost:8893/ 。（必須透過 server 開啟，不能直接點 html 檔。）

## 使用

1. 輸入代碼或名稱加入標的（最多 20 檔）。可一次貼上多檔：`2330 0056,00878` 後按 Enter。
2. 選擇區間（1M~10Y、YTD 或自訂），按「查詢」→ 只下載缺少的部分，通常 1~3 秒內完成。
3. 每次查詢自動記錄在下方「查詢歷史」：
   - **★ 釘選**：把常用組合（例如自己的庫存）固定在最上方；開啟網頁時會自動查詢第一組釘選組合。
   - **命名**：例如「我的庫存」「高股息比較」。
   - **重新查詢**：預設區間（如 1Y）會以今天為終點重算，方便追蹤；自訂區間則用原日期。
   - 紀錄中保存當時的報酬率，可與重新查詢的結果對照。
4. 表格的「區間除權息」滑鼠移上去可看每次配息/分割明細。

## 檔案

| 檔案 | 說明 |
|---|---|
| `server.py` | 本機伺服器 (只需 `requests` 套件) |
| `scripts/ondemand.py` | 即時下載 + 快取 + 後復權計算；也可命令列測試：`python scripts/ondemand.py 2330 --start 2024-01-01` |
| `index.html` / `js/main.js` / `css/style.css` | 前端 (搭配 `calc.js`、`chart.js`) |
| `start_Total-Return-Analyzer.bat` | Windows 一鍵啟動 |
| `start_Total-Return-Analyzer.command` | Mac 一鍵啟動 |
| `data/cache/{code}.json` | 已下載資料快取，查過的區間不再重抓 |
| `data/history.json` | 查詢歷史 |
| `data/stock_list.json` | 股票/ETF 清單 (每 7 天更新) |
| `data/manual_events.json` | 人工補錄事件 (如 0050 分割) |

## 資料來源

全部來自 FinMind（每檔每類資料只要 1 次 API 呼叫）：股價 `TaiwanStockPrice`、除權息 `TaiwanStockDividendResult`（上市與上櫃都有）、分割 `TaiwanStockSplitPrice`、減資 `TaiwanStockCapitalReductionReferencePrice`、IR0001 `TaiwanStockTotalReturnIndex`。
FinMind 股價失敗時自動改用 TWSE / TPEX 官方逐月下載（較慢）。`data/manual_events.json` 的人工事件仍會套用（若 API 已有相同分割則不重複）。

**FinMind 免費額度**：未登入約每小時 300 次。單檔首次查詢約 4 次呼叫，之後只補新日期；事件每天最多檢查一次。若常查很多檔，可到 FinMind 註冊取得 token，存成 `data/finmind_token.txt`（或設環境變數 `FINMIND_TOKEN`）提高額度。

## 計算方式

後復權因子法：`factor *= 除權息前收盤 / 除權息參考價`，涵蓋現金股利、股票股利、現金增資（假設必認）、分割、減資。
