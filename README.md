# PreMarket R16

Qt 6.8 / C++17 / QML 原生 Android ARM64 美股盤前字卡。70 個標的、15 頁、8 分類。保留手動更新及 R14 來源與驗證邏輯。不需 Pydroid。獨立套件 org.fred.premarket。

GitHub Actions 會直接從原始碼建置，產生美股圖示，先執行桌面測試，之後編譯、簽章與發布 APK。不需上傳 ZIP。未設定固定簽章 Secrets 時採臨時測試簽章，未來可能須移除舊版再安裝。

首版待 CI 和 Android 實機驗證。

R16：SwipeView 橫向換頁、ListView 垂直滑動、Android 狀態列留白，缺漏美股指數增加鉅亨與 StockQ 日線備援；原有成功來源不被覆寫。

R17: missing-only StockAnalysis historical close, Nasdaq index history, TWSE official monthly close, US Treasury yield, exact copper futures, STI and CNH historical fallback. No insecure redirect relaxation or substitute ETF/onshore currency. Device verification pending.

R18：15頁全部放大字體，調整列高、分類選單及按鈕；僅對缺少的SPX和STI加入Investing正確歷史指數網址。保留R17.1原有來源。實機待驗證。

R19：獨立手動驗證與70筆完整報表，驗證不覆蓋行情；股票、現貨指數及ECB參考匯率嘗試外部核對，其他項目明示未交叉驗證。R18下載路徑與UI保留。

R19.1：美股個股有較舊日期時，依本輪最新美股日收盤日期觸發 StockAnalysis 補查；未取得新日仍留異日警示。銅原始報價不硬轉換，明示單位和合約待核。

R20：依紐約時區與 NYSE 2026–2028 公布休市／提早收盤日計算應有交易日；核心過期不計分，保留舊行情但標明舊，對過期美股與指數使用既有來源補查。新增日期邊界測試；臨時休市或日曆超出範圍須人工核對。

R20.1：僅針對過期 SOX、IXIC、DJI 新增既有 Investing 歷史價格及 Yahoo 日線最後備援；驗證正確代號、交易日期及前一交易日，不覆蓋已取得的最新收盤。簽章流程不變。

R20.2：美股現貨指數、個股及 ADR 以 Yahoo Finance 日線優先，檢查交易日、前一交易日及代號；失敗再使用既有來源。台股、期貨、匯率及其他非美股現貨來源與簽章策略維持原樣。Yahoo 非官方公開 API 可能限流，實機待驗證。

R20.3：取消15張分頁、雙層分類按鈕與輪播，改單一垂直清單，13類標題，70個代號各顯示一次。保留核心摘要、字體、驗證、詳情、更新、全屏及原行情來源／簽章流程。

R20.4：亞洲九個海外指數新增 Yahoo 優先日線與各地時區檢查，台灣加權仍用證交所；美股及亞洲日期分別統計。亞洲交易日先以當地平日及收盤時間估算，休市／延遲皆標待核，不假設每個平日均開市。匯率期貨等其他項目未新增日曆驗證。UI 單頁及簽章策略保留。

R20.5：新增友達 AUOTY（美國 OTC，延遲行情）及中華電信 CHT，72 個唯一代號；保留奇景並標記台灣相關股。AUOTY 的 Yahoo 日線允許收盤前最後成交，但須同一交易日、收盤後至少20分鐘及前一交易日資料；StockAnalysis OTC歷史日線作備援。簽章流程不變。

R20.6：分類改為台灣海外存託憑證 ADR／GDR，新增台達電 DLELY（144A OTC，公開價格可能缺漏），奇景移至半導體。共73個唯一代號，DLELY 無有效報價時明示待核；Yahoo 優先、Investing 歷史資料備援。未確認即時行情可用性；不改簽章。

R20.7：台灣 ADR/GDR 先 StockAnalysis 歷史收盤（OTC 使用 OTC 路徑），再 Yahoo，最後鉅亨；已取得有效 DR 不重複查詢，其他美股與亞洲取價流程不改。驗證報表採各市場已完成的收盤／定盤日，VIX 按美股交易日，期貨等僅檢查最低日期門檻，不聲稱已驗證結算。外部驗證狀態明示。保留73項、UI及簽章流程。特殊休市仍待核；DLELY 報價可用性未確認。

R20.8：所有美股個股及台灣 ADR/GDR 統一 StockAnalysis → Yahoo → 鉅亨最後備援；DLELY 另保留原 Investing 補查。美股指數 Yahoo 優先，其餘 FRED/Cboe/Nasdaq/Investing/StockQ 等先於鉅亨。維持原亞洲、匯率、期貨等取得路徑、73 項、UI 及簽章流程。驗證模組維持 R20.7。新增一般美股 StockAnalysis 日期及代號解析測試。

R20.9：亞股從開市起檢查當日報價，Yahoo 日線收盤優先於快照、StockQ 當日報價備援；台股及亞股提早排入更新，盤中快照非正式收盤，舊日期標待核。核心美股權重達門檻即呈現。73項、美股來源順序及簽章不變。實機待驗證。

R20.10：海外亞股優先 StockQ 手機新版 → 手機舊版 → 桌機版，僅缺當日有效報價才轉 Yahoo。StockQ 亞洲總表未列 KOSDAQ，仍使用 Yahoo。保留日期、時間、漲跌驗證及台股證交所、美股既有路徑；行動版原始 HTML 實際數值尚待裝置驗證。

R20.11：Android 原生 WebView 載入 StockQ 手機版並讀取正常渲染的 DOM；單次手動更新、18 秒上限、僅有效當日資料合併，Yahoo 補缺漏。證交所與美股來源不變。Chromium 已驗證頁面渲染數字，Android 實機待驗證。

R20.12：依使用者要求移除韓國 KOSDAQ（^KQ11）及其備援映射，72 項。KOSPI 保留；R20.11 實機 StockQ 8/8 成功的 WebView 與其他來源、UI、簽章不變。
