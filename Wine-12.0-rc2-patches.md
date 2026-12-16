# Wine 12.0-rc2 額外補丁核對表

以 [WineHQ 12.0-rc2](https://gitlab.winehq.org/wine/wine/-/commit/a2dbe4e6354dfa797077a08d9674ddd274530a98)（`a2dbe4e6354`）為基底。依 [準備腳本](scripts/prepare-wine-source.sh) 的套用順序列出 **62 份補丁**，最終差異涵蓋 **80 個檔案**。包含沿用的舊修正、註解與測試。FEX 自身的補丁和預編譯圖形元件不計入。

點選本機編號可開啟實際補丁。來源欄記錄直接採用的上游提交或原始補丁。檔案欄列出該份補丁碰觸的所有檔案，路徑相對於 Wine 原始碼根目錄。

## 核對重點

- **顯示與 DXMT**　XOM 0008 提供介面，XTC 0005 恢復舊版 XOM 0013 的本機客製。XOM 0012–0015 搭配 XTC 0001 處理顯示與遮罩。DXMT 是主要後端，Mullion 僅供實驗。未另套 Hadron 0010、0038–0040。
- **名稱與識別碼**　XOM 0041、0042 統一各區域的顯示名稱。XTC 0006 將 XOM 0005 的 Bundle ID 覆寫為 `com.xivthecalamity.winecx.loader`。未加入 Hadron 0016 圖示修正。
- **近期新增**　Hadron 本機 0003–0007 是本次新增的五筆 Hadron 補丁。XOM 0034 僅改註解，0038、0039 僅改測試。
- **執行設定**　Wine 的 `HADRON_HARDWARE_TSO` 和 athei FEX 的 `FEX_HARDWARE_TSO` 是兩個獨立開關。後者預設嘗試啟用。補丁存在不代表選用功能已啟動。

## XOM · 49 份

[marzent/winecx 的 ff-wine-12](https://github.com/marzent/winecx/tree/84808b4fcc2dc0c69b777fb74881bbf6889ebef3)，全部 49 筆依原順序匯出。核對過套用此系列後的 Git 原始碼樹，與 `84808b4fcc2` 完全一致。

### 載入、裝置與同步介面

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0001](patches/wine/xom-wine/0001-ntdll-Add-support-for-hiding-wine-version-informatio.patch) | [2b8b590ecc7](https://github.com/marzent/winecx/commit/2b8b590ecc77479adb9ffcb81ae39e42559ad90e) | 提供全域或個別程式的 `HideWineExports` 設定，可隱藏 Wine 專屬的 ntdll 匯出函式。預設關閉。 | `dlls/ntdll/loader.c`<br>`dlls/ntdll/ntdll_misc.h` |
| [0002](patches/wine/xom-wine/0002-winemac.drv-map-cmd-and-option-keys-correctly-by-def.patch) | [a5fa03fc22b](https://github.com/marzent/winecx/commit/a5fa03fc22bfeb8a01ccb9bd8bd9b7a8c57f5bdd) | 左右 Option 預設對應 Alt，左右 Command 預設對應 Ctrl。 | `dlls/winemac.drv/macdrv_main.c` |
| [0003](patches/wine/xom-wine/0003-implement-unix-pid-maps-in-winedbg.patch) | [feb48261c30](https://github.com/marzent/winecx/commit/feb48261c30c35d8f440eb706b20040b2767afa5) | 在 winedbg 加入 `info processmap`，對照 Windows 與 Unix 的程序 ID。 | `programs/winedbg/dbg.y`<br>`programs/winedbg/debug.l`<br>`programs/winedbg/debugger.h`<br>`programs/winedbg/info.c` |
| [0004](patches/wine/xom-wine/0004-HACK-mscoree-Do-not-prompt-for-wine-mono-install.patch) | [a8fe9639776](https://github.com/marzent/winecx/commit/a8fe9639776e048be9be0b93f8290a52168fde73) | 停用安裝 Wine Mono 的提示。 | `dlls/mscoree/mscoree_main.c` |
| [0005](patches/wine/xom-wine/0005-loader-Set-custom-CFBundleIdentifier.patch) | [2aa1cc37ce0](https://github.com/marzent/winecx/commit/2aa1cc37ce003f674000d07264bfdad63c9cfa21) | 將 macOS Bundle ID 設為 `dezent.XIV-on-Mac.wine`。最終識別碼見 XTC 0006，顯示名稱見 0041、0042。 | `loader/wine_info.plist.in` |
| [0006](patches/wine/xom-wine/0006-winebus-Default-DisableHidraw-to-TRUE.patch) | [b68ed6e07db](https://github.com/marzent/winecx/commit/b68ed6e07dbf56d6249e4c7cb9c2d2d9df9f5672) | 將 `DisableHidraw` 預設設為開啟，停用 hidraw 輸入路徑。 | `dlls/winebus.sys/main.c` |
| [0007](patches/wine/xom-wine/0007-win32u-Default-EmulateModeset-to-TRUE.patch) | [9abc37ac261](https://github.com/marzent/winecx/commit/9abc37ac2614788f118d29a73386121ff566e62a) | 預設啟用 `EmulateModeset`，由 Wine 模擬顯示模式切換。 | `dlls/win32u/sysparams.c` |
| [0008](patches/wine/xom-wine/0008-winemac-Add-D3D-Metal-interface.patch) | [e2c16ebef4c](https://github.com/marzent/winecx/commit/e2c16ebef4c0479278db5d8e8dfe364dcb44470f) | 加入 D3D Metal 函式表與 Metal 圖層介面。最終 View 和 surface 管理由 XTC 0005 調整。 | `dlls/winemac.drv/Makefile.in`<br>`dlls/winemac.drv/d3dmetal.c`<br>`include/wine/gdi_driver.h` |
| [0009](patches/wine/xom-wine/0009-HACK-ntdll-Apply-CW-HACK-18947.patch) | [81e87cfdb23](https://github.com/marzent/winecx/commit/81e87cfdb2372019410bade71f1e495bf3b74d7d) | 跨程序寫入可執行頁面後切換執行權限，讓 Rosetta 重新翻譯修改過的程式碼（CW 18947）。 | `dlls/ntdll/unix/virtual.c` |
| [0010](patches/wine/xom-wine/0010-HACK-wineboot-Disable-wine-prefix-window.patch) | [2e2245d997a](https://github.com/marzent/winecx/commit/2e2245d997adae8c1e83ce9450ed27bd8bc8e7f3) | 隱藏建立或更新 Wine prefix 時的進度視窗。 | `programs/wineboot/wineboot.c` |
| [0011](patches/wine/xom-wine/0011-Add-msync.patch) | [14e8f563892](https://github.com/marzent/winecx/commit/14e8f5638921841e47f3a7a45c485b77a284afea) | 新增 macOS MSync 同步機制，由 `WINEMSYNC` 控制。Wine server 協定版本從 993 升至 994。 | `dlls/ntdll/Makefile.in`<br>`dlls/ntdll/unix/loader.c`<br>`dlls/ntdll/unix/msync.c`<br>`dlls/ntdll/unix/msync.h`<br>`dlls/ntdll/unix/sync.c`<br>`dlls/ntdll/unix/thread.c`<br>`include/wine/server_protocol.h`<br>`server/Makefile.in`<br>`server/inproc_sync.c`<br>`server/main.c`<br>`server/msync.c`<br>`server/msync.h`<br>`server/protocol.def`<br>`server/request_handlers.h`<br>`server/request_trace.h`<br>`server/thread.c` |

### 顯示、輸入法與執行緒同步

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0012](patches/wine/xom-wine/0012-HACK-winemac-Do-not-hide-swapchain-view.patch) | [1c4c97d801c](https://github.com/marzent/winecx/commit/1c4c97d801c369f7c2c85c3cb7b5120dbd716245) | 停用 GDI 畫面刷新時隱藏 client view 的邏輯，避免遮住 swapchain 畫面。 | `dlls/winemac.drv/surface.c` |
| [0013](patches/wine/xom-wine/0013-winemac-Do-not-flip-the-fullscreen-letterbox-layer-a.patch) | [ccf146c5fc4](https://github.com/marzent/winecx/commit/ccf146c5fc4071a85956ee8593dfe538235bf019) | 移除全螢幕黑邊圖層的額外翻轉，避免重複翻轉。 | `dlls/winemac.drv/cocoa_window.m` |
| [0014](patches/wine/xom-wine/0014-winemac-Respect-content-scale-when-drawing-fullscree.patch) | [4d25fdbc5bd](https://github.com/marzent/winecx/commit/4d25fdbc5bd0e7459cb60895d14e9b9e49b1bceb) | 依 content layer 的 `contentsScale` 換算遮罩位置與尺寸，處理 Retina 縮放。 | `dlls/winemac.drv/cocoa_window.m` |
| [0015](patches/wine/xom-wine/0015-winemac-Properly-store-fullscreen-info-in-macdrv_win.patch) | [136a96afe16](https://github.com/marzent/winecx/commit/136a96afe16e9a5a73dfd6228b000b75350b8215) | 把全螢幕旗標正規化為布林值，讓視窗狀態能正確儲存及比較。 | `dlls/winemac.drv/window.c` |
| [0016](patches/wine/xom-wine/0016-imm32-Return-FALSE-in-ImeProcessKey-for-closed-IME-c.patch) | [63f742a87c6](https://github.com/marzent/winecx/commit/63f742a87c6abf50b308c23ac29f930eeca39df8) | 輸入法關閉時讓 `ImeProcessKey` 回傳 FALSE，避免接手該次按鍵。 | `dlls/imm32/ime.c` |
| [0017](patches/wine/xom-wine/0017-ntdll-Make-futex-spinlock-adaptive.patch) | [6f223e96c31](https://github.com/marzent/winecx/commit/6f223e96c31d698cdceb1ae1433ad25b4f96d370) | 讓 futex 自旋鎖依競爭狀況調整自旋次數。 | `dlls/ntdll/sync.c` |
| [0018](patches/wine/xom-wine/0018-ntdll-Increase-number-of-futex-queues-to-1024.patch) | [11f375f5d94](https://github.com/marzent/winecx/commit/11f375f5d9434c54aa2f78fd8552dc231ad73f84) | 將 futex 等待佇列擴增至 1,024 個。 | `dlls/ntdll/sync.c` |
| [0019](patches/wine/xom-wine/0019-ntdll-Improve-futex-queue-selection-to-reduce-collis.patch) | [4f2bb5695b1](https://github.com/marzent/winecx/commit/4f2bb5695b116c248d807f7653c34c3b888e3d2c) | 修改 futex 位址對應佇列的演算法，降低不同位址落到相同佇列的機率。 | `dlls/ntdll/sync.c` |
| [0020](patches/wine/xom-wine/0020-ntdll-Relax-spinlock-barriers-to-Acquire-Release-sem.patch) | [2d6b4a8529c](https://github.com/marzent/winecx/commit/2d6b4a8529ce2d2e179f7f6011445936976eaca6) | 將自旋鎖的記憶體排序調整為取得／釋放語意（acquire/release）。 | `dlls/ntdll/sync.c` |
| [0021](patches/wine/xom-wine/0021-ntdll-Use-an-ARM-optimized-yield-for-spinlocks.patch) | [b4218cab037](https://github.com/marzent/winecx/commit/b4218cab0375560ccbd35520a5eedffa49f13af7) | ARM 自旋等待使用適合該架構的讓步指令。 | `dlls/ntdll/sync.c` |

### AF_UNIX 與 Winsock

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0022](patches/wine/xom-wine/0022-server-Allow-for-deletion-of-socket-files.patch) | [3af82115316](https://github.com/marzent/winecx/commit/3af8211531661913c03a0b658257432cca91ea58) | 允許以關閉時刪除的方式移除 Unix socket 檔案。 | `server/fd.c` |
| [0023](patches/wine/xom-wine/0023-server-fixup-for-Allow-for-deletion-of-socket-files.patch) | [1dc9b91d8eb](https://github.com/marzent/winecx/commit/1dc9b91d8eb181afa7cbbfd66ebe91f19f189354) | 修正 0022 的開檔失敗判斷，區分 socket 與一般錯誤，避免對無效檔案描述元執行截斷。 | `server/fd.c` |
| [0024](patches/wine/xom-wine/0024-server-open-bound-AF_UNIX-sockets-as-reparse-points.patch) | [bf6ab6cfaec](https://github.com/marzent/winecx/commit/bf6ab6cfaecc6693f36fb08a60eea8dfe6ff08bd) | 讓已綁定的 AF_UNIX socket 能以重新剖析點（reparse point）開啟。 | `server/fd.c` |
| [0025](patches/wine/xom-wine/0025-server-in-open_fd-avoid-additional-call-stat-after-f.patch) | [512e4320a7c](https://github.com/marzent/winecx/commit/512e4320a7c0af637ddb8501300d471c2d6a7b24) | 開檔失敗後避免額外的 `stat()` 查詢。 | `server/fd.c` |
| [0026](patches/wine/xom-wine/0026-server-Introduce-error-when-attempting-to-create-a-S.patch) | [1177c1bc997](https://github.com/marzent/winecx/commit/1177c1bc997406315a5b6fef3dcf950de0f5aa0f) | 建立不支援的 AF_UNIX 資料報 socket 時回報錯誤。 | `server/sock.c` |
| [0027](patches/wine/xom-wine/0027-server-Add-support-for-AF_UNIX-sockets.patch) | [a7ed203056e](https://github.com/marzent/winecx/commit/a7ed203056e6a718d8a6575d7169423189ac8e2b) | 在 wineserver 加入 AF_UNIX socket 的位址與連線處理。 | `server/sock.c` |
| [0028](patches/wine/xom-wine/0028-server-Fix-getsockname-and-accept-on-AF_UNIX-sockets.patch) | [0aae8981919](https://github.com/marzent/winecx/commit/0aae898191931a5a213d7cef2862b7bc86364c4c) | 修正 AF_UNIX 的 `getsockname()` 與 `accept()` 位址回傳。 | `server/sock.c` |
| [0029](patches/wine/xom-wine/0029-server-give-AF_UNIX-sockets-their-family-before-bind.patch) | [69f28dfc72b](https://github.com/marzent/winecx/commit/69f28dfc72b5c2f934a5020965591b9346d69865) | 在 `bind()` 前就記錄 AF_UNIX 位址族別。 | `server/sock.c` |
| [0030](patches/wine/xom-wine/0030-server-harden-the-AF_UNIX-socket-path-handling.patch) | [dfe712c298b](https://github.com/marzent/winecx/commit/dfe712c298b49e22d04f481602397e8a3c06a46f) | 檢查 Unix socket 路徑長度並修正工作目錄還原。 | `server/sock.c` |
| [0031](patches/wine/xom-wine/0031-ntdll-report-bound-AF_UNIX-sockets-as-reparse-points.patch) | [279ef025e7e](https://github.com/marzent/winecx/commit/279ef025e7ed4d8892e93811fb359c993bd01d51) | 依路徑查詢已綁定的 AF_UNIX socket 時，回報重新剖析點屬性。 | `dlls/ntdll/unix/file.c` |
| [0032](patches/wine/xom-wine/0032-ntdll-report-AF_UNIX-sockets-as-reparse-points-for-h.patch) | [7749a3f5a61](https://github.com/marzent/winecx/commit/7749a3f5a615c8420893a90f2d901b7759e6344e) | 透過控制代碼查詢 AF_UNIX socket 時，也回報重新剖析點屬性。 | `dlls/ntdll/unix/file.c` |
| [0033](patches/wine/xom-wine/0033-ws2_32-Add-support-for-AF_UNIX-sockets.patch) | [80c72c23b36](https://github.com/marzent/winecx/commit/80c72c23b36f5130d6318568f6c524fe7eb0a505) | 在 Winsock 和 ntdll 補上 AF_UNIX 位址轉換及 socket 操作。 | `dlls/ntdll/unix/socket.c`<br>`dlls/ws2_32/socket.c`<br>`dlls/ws2_32/ws2_32_private.h` |
| [0034](patches/wine/xom-wine/0034-ws2_32-Add-note-in-bind-for-AF_UNIX-sockets.patch) | [0d2a86c2475](https://github.com/marzent/winecx/commit/0d2a86c247598db03c4501ca3a9378c2b2553c5f) | 僅加註解，說明 `bind()` 緩衝區附加 Unix 路徑的格式與長度。 | `dlls/ws2_32/socket.c` |
| [0035](patches/wine/xom-wine/0035-ws2_32-pass-the-Unix-path-to-the-server-in-ConnectEx.patch) | [bdf1016f138](https://github.com/marzent/winecx/commit/bdf1016f138c9c4853e37f4ce3e2bf982c2ecd44) | 在 AF_UNIX 的 `ConnectEx()` 將 Unix 路徑傳給 wineserver。 | `dlls/ws2_32/socket.c` |
| [0036](patches/wine/xom-wine/0036-ws2_32-assign-a-path-for-an-AF_UNIX-autobind.patch) | [7b5119b0c70](https://github.com/marzent/winecx/commit/7b5119b0c702ac12876ed6630b3a23617ca806f3) | 自動綁定 AF_UNIX socket 時配置路徑。 | `dlls/ws2_32/socket.c` |
| [0037](patches/wine/xom-wine/0037-ws2_32-Implement-WSAIoctl-SIO_AF_UNIX_GETPEERPID.patch) | [ce829edab85](https://github.com/marzent/winecx/commit/ce829edab85c67304bf7f68b9962f0de3e9f6da5) | 實作 `SIO_AF_UNIX_GETPEERPID`，可透過 WSAIoctl 查詢連線對端的程序 ID。 | `dlls/ntdll/unix/socket.c`<br>`dlls/ws2_32/socket.c`<br>`include/afunix.h`<br>`include/wine/afd.h`<br>`server/sock.c` |
| [0038](patches/wine/xom-wine/0038-ws2_32-add-test-for-WSAioctl-SIO_AF_UNIX_GETPEERPID.patch) | [44921a40d73](https://github.com/marzent/winecx/commit/44921a40d735481aa7c4f2b6f930da56d2fe39d7) | 僅新增取得對端程序 ID 的 Winsock 測試。 | `dlls/ws2_32/tests/sock.c` |
| [0039](patches/wine/xom-wine/0039-ws2_32-Add-alternative-path-variants-for-getpeerpid-.patch) | [53b4b6c39b3](https://github.com/marzent/winecx/commit/53b4b6c39b3085385f74a047d0f36104c8796efe) | 僅擴充 0038 的測試，涵蓋其他路徑形式。 | `dlls/ws2_32/tests/sock.c` |

### DirectInput、應用程式名稱、滑鼠與 macOS 相容性

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0040](patches/wine/xom-wine/0040-dinput-replace-SendMessageW-with-SendNotifyMessageW-.patch) | [d871b64d6be](https://github.com/marzent/winecx/commit/d871b64d6be50fbba50a69f69e4abaee28ea872d) | 在 DirectInput 的 CBT hook 改用 `SendNotifyMessageW`，避免同步等待其他執行緒處理訊息。 | `dlls/dinput/dinput_main.c` |
| [0041](patches/wine/xom-wine/0041-loader-Personalize-bundle-name.patch) | [97a4c1c991d](https://github.com/marzent/winecx/commit/97a4c1c991d4e74ff28f87cbb05d7c89b14a163d) | 將 macOS Bundle 名稱設為 `FINAL FANTASY XIV`。 | `loader/wine_info.plist.in` |
| [0042](patches/wine/xom-wine/0042-winemac-Personalize-global-menu-name.patch) | [802ccb96343](https://github.com/marzent/winecx/commit/802ccb9634362325a96363bed97d56bc8c4089dc) | 將 macOS 全域選單中的應用程式名稱設為 `FINAL FANTASY XIV`。 | `dlls/winemac.drv/winemac.rc` |
| [0043](patches/wine/xom-wine/0043-winemac-Reimplement-macdrv_GetCursorPos-with-CGEvent.patch) | [94290207966](https://github.com/marzent/winecx/commit/942902079669e92525dbfe22bb7afc1bd9014cb9) | 以 CGEvent 取得游標位置，重作 `macdrv_GetCursorPos`。 | `dlls/winemac.drv/cocoa_app.m`<br>`dlls/winemac.drv/macdrv_cocoa.h`<br>`dlls/winemac.drv/mouse.c` |
| [0044](patches/wine/xom-wine/0044-winemac-Remove-the-mouse-confinement-availability-ch.patch) | [d1586ed0e7b](https://github.com/marzent/winecx/commit/d1586ed0e7b69ff1a55296fb31e6c7199154a0d0) | 移除滑鼠限制區域功能的可用性檢查。 | `dlls/winemac.drv/cocoa_app.m`<br>`dlls/winemac.drv/cocoa_cursorclipping.h`<br>`dlls/winemac.drv/cocoa_cursorclipping.m` |
| [0045](patches/wine/xom-wine/0045-winemac-Use-Quartz-hit-testing-if-possible.patch) | [e9591f2c868](https://github.com/marzent/winecx/commit/e9591f2c8687db9204553e678f1a90a6aa834734) | 可行時採用 Quartz 判定滑鼠事件應送往哪個視窗。 | `dlls/winemac.drv/cocoa_app.m` |
| [0046](patches/wine/xom-wine/0046-winemac-Replace-hidden-cursor-with-transparent-curso.patch) | [a7758af4e4a](https://github.com/marzent/winecx/commit/a7758af4e4a443d1902181809a976d8ce74fae6b) | 以透明游標取代直接隱藏系統游標。 | `dlls/winemac.drv/cocoa_app.h`<br>`dlls/winemac.drv/cocoa_app.m` |
| [0047](patches/wine/xom-wine/0047-HACK-ntdll-Restore-x86_64-Mac-specific-TEB-access-wo.patch) | [106ede7f95d](https://github.com/marzent/winecx/commit/106ede7f95db18531759c9ae51583ef30a0385b0) | 恢復 macOS x86_64 存取執行緒環境區塊（TEB）的相容性處理，涵蓋載入、訊號及執行緒初始化。 | `dlls/ntdll/loader.c`<br>`dlls/ntdll/signal_x86_64.c`<br>`dlls/ntdll/unix/loader.c`<br>`dlls/ntdll/unix/signal_x86_64.c`<br>`dlls/ntdll/unix/thread.c` |
| [0048](patches/wine/xom-wine/0048-HACK-winemac-Do-not-accumulate-GCMouse-events.patch) | [18187a608ea](https://github.com/marzent/winecx/commit/18187a608ea7c0ccb5d1c64deb2cb2141c7d308f) | GCMouse 移動事件使用 `MOUSEEVENTF_MOVE_NOCOALESCE`，避免合併位移。 | `dlls/winemac.drv/cocoa_gcmouse.m` |
| [0049](patches/wine/xom-wine/0049-server-Don-t-discard-Mach-ports-from-other-processes.patch) | [84808b4fcc2](https://github.com/marzent/winecx/commit/84808b4fcc2dc0c69b777fb74881bbf6889ebef3) | 不同程序共用 Mach port 時，把先抵達的其他程序連接埠排入傳送執行緒的佇列，避免誤丟。 | `server/mach.c` |

## XTC · 6 份

前三筆依 [XTC README](patches/wine/xtc-wine/README.md) 列出 PlusoneChiang/winecx 的來源編號，另列補丁內的 cherry-pick 紀錄。兩組編號不同，目前的 winecx 子模組無法解析這六個提交，尚未確認其歷史對應關係。0004 取自 athei/wine，0005 取自本專案歷史。

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0001](patches/wine/xtc-wine/0001-winemac-fix-fullscreen-mask-coordinates.patch) | README `e94ccd80522`<br>補丁註記 `460d5a01b00` | 以可見區域左上角為原點，將桌面座標轉成遮罩局部座標。處理副螢幕偏移，再由 XOM 0014 換算縮放比例。 | `dlls/winemac.drv/window.c` |
| [0002](patches/wine/xtc-wine/0002-fix-video-playback.patch) | README `f2333df5004`<br>補丁註記 `f301f3a7ef3` | 修正媒體緩衝區大小與對齊、影片樣本長度、WMV 預取及暫停／恢復，並補上配置器測試。 | `dlls/quartz/memallocator.c`<br>`dlls/quartz/tests/memallocator.c`<br>`dlls/winegstreamer/quartz_parser.c`<br>`dlls/winegstreamer/wm_reader.c`<br>`dlls/wmvcore/async_reader.c` |
| [0003](patches/wine/xtc-wine/0003-winecoreaudio-fix-device-notifications.patch) | README `cd2c8cdc74b`<br>補丁註記 `5c5c752c2c9` | 修正 CoreAudio 裝置與預設輸出變更通知、裝置不存在及參考釋放，配合更新 MMDevAPI 和其他音訊驅動介面。 | `dlls/mmdevapi/devenum.c`<br>`dlls/mmdevapi/main.c`<br>`dlls/mmdevapi/mmdevapi_private.h`<br>`dlls/mmdevapi/unixlib.h`<br>`dlls/winealsa.drv/alsa.c`<br>`dlls/winecoreaudio.drv/coreaudio.c`<br>`dlls/wineoss.drv/oss.c`<br>`dlls/winepulse.drv/pulse.c`<br>`dlls/winmm/waveform.c` |
| [0004](patches/wine/xtc-wine/0004-winemac-turn-off-input-context-autofill.patch) | [athei/wine 42a108cc805](https://github.com/athei/wine/commit/42a108cc8059b193edbc2698fdb998ce97813b22) | 預設關閉 AppKit 輸入上下文的 AutoFill。 | `dlls/winemac.drv/cocoa_app.m` |
| [0005](patches/wine/xtc-wine/0005-winemac-support-DXMT-and-Mullion.patch) | [本專案 2e6c083](https://github.com/PlusoneChiang/ffxiv-wine/commit/2e6c08336bde27530f3b42ca8729c206789ff11c) | 在 XOM 0008 上改回原生 Cocoa Metal View。每個 swapchain 建立自己的 surface，登記尺寸更新並由 Metal View 保留參考，另處理建立失敗。 | `dlls/winemac.drv/cocoa_window.m`<br>`dlls/winemac.drv/d3dmetal.c`<br>`dlls/winemac.drv/macdrv.h`<br>`dlls/winemac.drv/window.c`<br>`include/wine/gdi_driver.h` |
| [0006](patches/wine/xtc-wine/0006-loader-set-XTC-bundle-identifier.patch) | 本專案 | 將 Wine loader 的 Bundle ID 改為 `com.xivthecalamity.winecx.loader`，保留遊戲顯示名稱。 | `loader/wine_info.plist.in` |

## Hadron · 7 份

[Broyojo/hadron 的 Wine 系列](https://github.com/Broyojo/hadron/tree/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine) 固定在 `09d4f4e57aa`，原始基底為 WineHQ 11.23。來源欄為 Hadron 原編號，與本機編號不同。

| 本機 | 來源 | 調整內容 | 修改檔案 |
|---|---|---|---|
| [0001](patches/wine/hadron-wine/0001-ntdll-Enable-hardware-TSO-on-every-thread-on-arm64-m.patch) | [Hadron 0006](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0006-ntdll-Enable-hardware-TSO-on-every-thread-on-arm64-m.patch) | 設定 `HADRON_HARDWARE_TSO=1` 時，在 ARM64 macOS 的 Wine 執行緒啟用硬體 TSO，並在訊號處理後恢復。此開關預設關閉。 | `dlls/ntdll/unix/server.c`<br>`dlls/ntdll/unix/signal_arm64.c`<br>`dlls/ntdll/unix/unix_private.h` |
| [0002](patches/wine/hadron-wine/0002-ntdll-Back-x86-emulator-JIT-code-buffers-with-MAP_JI.patch) | [Hadron 0007](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0007-ntdll-Back-x86-emulator-JIT-code-buffers-with-MAP_JI.patch) | 讓 FEX 使用 `MEM_EXTENDED_PARAMETER_WINE_UNIX_JIT` 請求 MAP_JIT 記憶體，支援執行緒各自切換 JIT 寫入權限。 | `dlls/ntdll/unix/virtual.c`<br>`include/winternl.h` |
| [0003](patches/wine/hadron-wine/0003-ntdll-Report-the-ARM64-ID-registers-on-macOS.patch) | [Hadron 0015](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0015-ntdll-Report-the-ARM64-ID-registers-on-macOS.patch) | 以 macOS 回報的 CPU 功能建立 ARM64 ID 暫存器資料，透過 SMBIOS 及登錄讓 FEX 偵測主機能力。 | `dlls/ntdll/unix/system.c` |
| [0004](patches/wine/hadron-wine/0004-ntdll-Skip-occupied-host-mappings-in-macOS-address-s.patch) | [Hadron 0019](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0019-ntdll-Skip-occupied-host-mappings-in-macOS-address-s.patch) | 搜尋位址空間遇到已占用的 macOS 映射時，查詢範圍並跳過，避免逐一重試候選位址。 | `dlls/ntdll/unix/virtual.c` |
| [0005](patches/wine/hadron-wine/0005-ntdll-Return-FALSE-from-RtlIsEcCode-for-addresses-ab.patch) | [Hadron 0033](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0033-ntdll-Return-FALSE-from-RtlIsEcCode-for-addresses-ab.patch) | 讓 EC 點陣圖涵蓋 47 位元使用者位址空間，`RtlIsEcCode` 對超出範圍的位址直接回傳 FALSE。 | `dlls/ntdll/signal_arm64ec.c`<br>`dlls/ntdll/unix/virtual.c` |
| [0006](patches/wine/hadron-wine/0006-ntdll-Keep-top-down-searches-for-free-memory-above-t.patch) | [Hadron 0044](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0044-ntdll-Keep-top-down-searches-for-free-memory-above-t.patch) | 由高位址向下搜尋可用記憶體時，遵守呼叫端指定的最低位址。 | `dlls/ntdll/unix/virtual.c` |
| [0007](patches/wine/hadron-wine/0007-ntdll-Stop-dispatching-when-a-frame-unwinds-to-itsel.patch) | [Hadron 0047](https://github.com/Broyojo/hadron/blob/09d4f4e57aa14ebaba6284a9614024ffe4c54b4d/patches/wine/0047-ntdll-Stop-dispatching-when-a-frame-unwinds-to-itsel.patch) | ARM64／ARM64EC 例外堆疊展開若回到相同程式計數器和堆疊指標，停止重複走訪該框架。 | `dlls/ntdll/signal_arm64.c`<br>`dlls/ntdll/signal_arm64ec.c` |
