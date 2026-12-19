# HANDOFF — 日語學習 Godot 版（Nihongo）

> 接手的 Claude（任何電腦、任何帳號）：開工前先讀完這份文件，再看 `git log`。
> 收工前：更新「進度紀錄」和「待辦」再 commit。
> 使用者偏好：一律用**繁體中文**回覆；Godot 操作說明要具體（節點名稱、Inspector 位置、程式碼放哪裡）。

## 專案是什麼
- 日語文法＋單字學習 App（JLPT N5～N1），從網頁版 `languages_learning`（已設 private，舊版參考用）移植而來。
- 引擎：**Godot 4.6.1**（使用者電腦：Godot_v4.6.1-stable_win64），renderer 用 Mobile。
- 目標平台：Android、iOS、Windows、Web（HTML5）。直式畫面，基準解析度 720×1280，stretch = canvas_items / expand。
- 使用者的 Godot 專案資料夾：`D:\Engine\Godot\Game_Create\projects\`。

## 結構
| 路徑 | 內容 |
|---|---|
| `data/vocab.json` | 單字 8,209 筆：`{w 單字, r 讀音, zh, en, pos, ex 例句, exzh, exen, lv}` |
| `data/grammar.json` | 文法 579 條：`{g 文法, m 說明, u 接續, lv, ex:[[日文, 中譯, 英譯], ...]}` |
| `assets/fonts/` | Noto Sans JP／TC（只保留資料用到的字，約 2.4MB／檔）。資料新增字元時要重新做子集 |
| `assets/voice/ja_N5.bin/.json` | N5 單字日文預錄語音包（648 段 ogg 串接＋索引 `{md5(朗讀文字): [位移, 長度]}`）。Speech 會優先播放，沒有才用系統 TTS。產生方式：pyopenjtalk-plus＋tohoku-f01 HTS 聲音（CC-BY 4.0，見 CREDITS.md） |
| `assets/sfx/` | 答對、答錯音效（Python 合成，同網頁版音色） |
| `scripts/autoload/Data.gd` | 載入資料；日文工具 `plain()` 去振假名、`kana()` 轉假名、`speak_text()` 朗讀用文字 |
| `scripts/autoload/Settings.gd` | 設定（ConfigFile → `user://settings.cfg`）：ql、gd、gl、voice、hide；秒數常數 |
| `scripts/autoload/Speech.gd` | 系統 TTS（`DisplayServer.tts_*`），`speak_seq([[文字, "ja"/"zh_TW"/"en"], ...])` 依序唸 |
| `scripts/autoload/Sfx.gd` | 播放音效 |
| `scripts/UI.gd` | `class_name UI`：配色、主題、字型、建構按鈕／標籤／切換列的工具函式 |
| `scripts/Main.gd` | 主畫面；`go("頁面", args)` 切換頁面，保存 `kind`（v/g）與 `lv` |
| `scripts/screens/` | 各頁面（全部用程式碼建構 UI，繼承 `Screen.gd`）：Home、Levels、LevelList、Card、QuizMenu、Quiz、Result |
| `scripts/runner/Runner3D.gd` | 三軌道 3D 跑酷（暫代美術，方塊拼成） |
| `tests/SelfTest.gd` | 自動測試 |
| `tests/Shots.gd` | 自動截圖 |

## 功能（與網頁版相同）
- 首頁 → 文法／單字 → 等級 → 列表（搜尋日中英）→ 學習卡（例句中英、朗讀）。
- 測驗：三軌道跑酷；起始 100 分，答對 +10、答錯／超時 −10，歸零失敗、出完通關。
  - 單字：題目是意思（題目語言 中／英／中英），選單字；每題 30 秒。
  - 文法：題目是例句，選對應例句；出題方向（日→譯／譯→日）、翻譯語言（中／英，一次一種）；每題 60 秒；答完顯示文法。
  - 錯誤選項：同等級其他項目（文法避開同一文法）。
  - 手機滑動：左滑＝1、上滑＝2、右滑＝3、下滑＝重聽（`Quiz._input` 攔截觸控，滑動成立時吃掉事件避免誤按按鈕；電腦用滑鼠拖曳也可以）。
  - 操作：1/←/A 左、2/↑/W/S/Enter 中、3/→/D 右，空白鍵／R 重聽；語音唸選項時前面唸「1、2、3」。
  - 語音模式逾時視為選中間；隱藏文字模式答完才顯示。

## 測試方法（在 Linux 工作環境）
```bash
G=Godot_v4.6.1-stable_linux.x86_64
$G --headless --path . --import            # 匯入資源
$G --headless --path . -- --selftest        # 自動測試，看到 FAIL 或 ERROR 就有問題
xvfb-run -a -s "-screen 0 720x1280x24" $G --path . --rendering-driver opengl3 --resolution 720x1280 -- --shots=/tmp/shots   # 截圖
```

## 商業模式（已決定，尚未實作）
- N5 免費；N4～N1 付費解鎖（買斷）＋訂閱制（月費）＋廣告＋付費去廣告。
- 需要：Google Play Billing、Apple StoreKit、AdMob 外掛；Web 版另議。

## 待辦
- [ ] 第二階段美術：跑酷場景與角色用 Blender 做（使用者電腦有 Blender 2.90.1，太舊，建議裝新版或在工作環境用 bpy 產生 .glb）；選單／角色插圖用 ComfyUI 畫 2D 日系風格。
- [ ] 第三階段：付費解鎖、訂閱、廣告、去廣告。
- [ ] 語音包：目前只有 N5 單字；待決定是否擴充到例句、N4～N1（建議 N4～N1 解鎖後下載到 user://voice/），以及是否換更好的語音引擎（VOICEVOX／Kokoro 需要允許 GitHub Release 或 Hugging Face 網域）。
- [ ] App 內放 CREDITS（CC-BY 需標示）。
- [ ] 各平台實機測試語音。
- [ ] App 圖示、啟動畫面。

## 進度紀錄
- 2026-12-19（三）：測驗加入手機滑動操作。
- 2026-12-19（二）：加入 N5 單字日文預錄語音包，Speech 優先播放；使用者 Windows 沒有日文系統語音，實測確認需要預錄。
- 2026-12-19：第一階段完成。網頁版功能全部移植到 Godot 4.6.1；自動測試通過；截圖確認畫面。
