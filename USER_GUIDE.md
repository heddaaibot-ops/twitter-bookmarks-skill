# Twitter 書籤授權給 AI Agent - 完整指南

讓你的 AI Agent 讀取 Twitter 書籤，無需付費 API，只需 3 分鐘！

---

## 🎯 為什麼用這個方法？

### ✅ 優點

| 特點 | 這個方法 | Twitter API |
|------|---------|-------------|
| **費用** | 完全免費 | $100+/月 |
| **權限** | 只讀書籤 | 完整帳號權限 |
| **設置** | 3 分鐘 | 複雜申請流程 |
| **安全性** | 最小權限 | 需要完整授權 |

### 🔒 安全保證

- ✅ **只讀權限**：Agent 只能看書籤，不能發推文、改資料、刪除內容
- ✅ **最小 Cookies**：只提取 2 個必要的 Cookie（auth_token 和 ct0）
- ✅ **自動過期**：7-14 天自動失效
- ✅ **可隨時撤銷**：登出所有設備即可撤銷

---

## 📋 完整流程（3 步驟）

### 第 1 步：在 Safari 登入 Twitter

> ⏱️ 需時：30 秒

1. 打開 **Safari 瀏覽器**（必須是 Safari！）
2. 前往 [https://x.com](https://x.com)
3. 登入你的 Twitter 帳號
4. 點擊「書籤」確認可以看到你的書籤

**為什麼必須用 Safari？**
- Safari 的 Cookies 權限最受限，最安全
- 只包含基本認證信息，不會有其他敏感權限

---

### 第 2 步：提取 Cookies

> ⏱️ 需時：1 分鐘

打開**終端機**（Terminal），複製貼上以下指令：

```bash
# 下載提取腳本
curl -o ~/Downloads/extract-twitter-cookies.sh https://raw.githubusercontent.com/YOUR_REPO/twitter-bookmarks-skill/main/extract-twitter-cookies.sh

# 賦予執行權限
chmod +x ~/Downloads/extract-twitter-cookies.sh

# 執行提取
~/Downloads/extract-twitter-cookies.sh
```

**或者手動下載：**

1. 下載 `extract-twitter-cookies.sh` 到你的電腦
2. 雙擊執行，或在終端機執行：
   ```bash
   bash ~/Downloads/extract-twitter-cookies.sh
   ```

**執行後你會看到：**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Twitter 書籤 Cookies 提取工具
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

步驟 1: 檢查 Safari Cookies...
✓ Safari Cookies 文件存在

步驟 2: 提取 Twitter Cookies...
✓ 成功提取 Cookies
   有效期限: 7 天

步驟 3: 生成安裝腳本...
✓ 安裝腳本已生成

步驟 4: 打包文件...
✓ 打包完成

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ Cookies 提取完成！
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📦 文件位置:
   /Users/你的用戶名/Downloads/twitter-cookies.zip

📊 Cookies 信息:
   權限: 只讀書籤（無其他權限）
   有效期: 7 天

📤 下一步:
   1. 將 twitter-cookies.zip 發送給你的 Agent
   2. 告訴 Agent: "請安裝這個 twitter-cookies.zip，讓你能讀取我的 Twitter 書籤"
```

完成後，你會在 `Downloads` 資料夾看到 `twitter-cookies.zip`

---

### 第 3 步：發送給 Agent

> ⏱️ 需時：1 分鐘

1. **找到文件**：
   - 位置：`~/Downloads/twitter-cookies.zip`
   - 或在 Finder → 下載項目

2. **發送給 Agent**：
   - 如果是 Telegram：直接拖拽文件發送
   - 如果是其他平台：上傳文件

3. **告訴 Agent**：
   ```
   請安裝這個 twitter-cookies.zip，讓你能讀取我的 Twitter 書籤
   ```

4. **Agent 會自動安裝**：
   ```
   收到！我正在安裝 Twitter 書籤讀取權限...

   ✓ Cookies 已安裝
   ✓ Bird CLI 已就緒
   ✓ 有效期限: 7 天

   安裝完成！現在我可以讀取你的 Twitter 書籤了。
   ```

---

## 🤖 Agent 能做什麼

安裝完成後，你可以要求 Agent：

### 📖 基本功能

```
顯示我最近的 10 個 Twitter 書籤
```

```
我有多少個書籤？
```

```
顯示我最新的書籤
```

### 🔍 分析功能

```
分析我的書籤，哪些適合寫成推文？
```

```
把我的書籤分成：學習資料 vs 推文素材
```

```
找出我書籤中最有價值的內容
```

### 🎯 主題搜尋

```
找出我書籤中關於 AI 的內容
```

```
我書籤裡有哪些關於投資的推文？
```

```
幫我找關於 Web3 的書籤
```

### 📊 深度分析

```
分析我的書籤，給我 5 個推文靈感
```

```
我最常收藏哪些主題的推文？
```

```
推薦 3 個我書籤中最值得深入學習的內容
```

---

## 🔧 常見問題

### Q1: Cookies 多久會過期？

**A:** 通常 7-14 天。過期後 Agent 會提醒你：

```
提醒：你的 Twitter Cookies 還有 1 天就要過期了。

請重新執行 extract-twitter-cookies.sh 並發送新的文件給我。
```

重新執行第 2-3 步即可更新。

---

### Q2: 這樣會不會給 Agent 太多權限？

**A:** 不會！這個方法**只給讀取書籤**的權限：

| Agent 能做的 | Agent 不能做的 |
|-------------|---------------|
| ✅ 讀取你的書籤 | ❌ 發推文 |
| ✅ 查看書籤內容 | ❌ 修改個人資料 |
| ✅ 分析書籤數據 | ❌ 刪除書籤 |
|  | ❌ 關注/取消關注 |
|  | ❌ 按讚/轉推 |
|  | ❌ 發私訊 |
|  | ❌ 修改設定 |

---

### Q3: 我可以隨時撤銷權限嗎？

**A:** 可以！兩種方式：

**方式 1：登出所有設備**
1. Twitter → 設定和隱私 → 安全性與帳號存取
2. 已連線的應用程式 → 登出所有設備
3. 所有 Cookies 立即失效

**方式 2：等待自動過期**
- Cookies 會在 7-14 天後自動過期
- 不需要手動操作

---

### Q4: 為什麼不用 Twitter API？

**A:** Twitter API 有三大問題：

| 問題 | Twitter API | 這個方法 |
|------|-------------|---------|
| 💰 **費用** | $100+/月 | 完全免費 |
| 🔐 **權限** | 需要完整帳號權限 | 只讀書籤 |
| 📝 **設置** | 申請開發者帳號、填表單、等審核 | 3 分鐘搞定 |

---

### Q5: 其他瀏覽器可以嗎？

**A:** 建議使用 **Safari**，原因：

- Safari 的 Cookies 權限最受限
- 不包含其他瀏覽器可能有的額外權限
- macOS 原生支援，最穩定

Chrome/Firefox 的 Cookies 可能包含更多資訊，不夠安全。

---

### Q6: 會不會洩漏我的個人資料？

**A:** 不會！原因：

1. **只提取 2 個 Cookie**：
   - `auth_token`：基本認證
   - `ct0`：CSRF 保護
   - 不包含密碼、信用卡、個人資料

2. **只讀權限**：
   - 只能讀取公開書籤內容
   - 無法修改任何資料

3. **本地處理**：
   - Cookies 只儲存在你的電腦
   - Agent 只在本地使用
   - 不上傳到任何雲端服務

---

### Q7: 如果提取失敗怎麼辦？

**A:** 檢查清單：

- [ ] 是否使用 macOS？（目前只支援 macOS）
- [ ] 是否使用 Safari 瀏覽器？
- [ ] 是否已在 Safari 登入 Twitter？
- [ ] 是否可以在 Safari 看到書籤？
- [ ] 是否有 Python 3？（macOS 內建）

如果都確認了還是失敗，請檢查錯誤訊息並回報。

---

### Q8: 在公司電腦上安全嗎？

**A:** 建議：

✅ **可以用於**：
- 個人電腦
- 家用電腦
- 完全控制的設備

⚠️ **謹慎使用於**：
- 公司電腦（可能有監控軟體）
- 共用電腦（其他人可能存取）

💡 **最佳實踐**：
- 在個人設備登入 Safari
- 提取 Cookies 後登出
- 將 zip 文件傳到安全的 Agent

---

## 🔄 更新 Cookies 流程

當 Cookies 過期時（7-14 天後），重複以下步驟即可：

1. ✅ 確認 Safari 已登入 Twitter
2. ✅ 執行 `extract-twitter-cookies.sh`
3. ✅ 發送新的 `twitter-cookies.zip` 給 Agent
4. ✅ Agent 自動更新

**不需要**重新安裝 Bird CLI 或其他工具。

---

## 📞 獲取幫助

### 遇到問題？

1. **檢查常見問題**：參考上方 Q&A
2. **查看錯誤訊息**：終端機會顯示具體錯誤
3. **尋求幫助**：在 GitHub Issues 提問

### 回報錯誤

請提供：
- macOS 版本
- Safari 版本
- 錯誤訊息截圖
- 執行步驟

---

## 🎓 技術說明（進階用戶）

### Cookie 提取原理

Safari 將 Cookies 儲存在二進制文件：
```
~/Library/Cookies/Cookies.binarycookies
```

我們的腳本：
1. 讀取二進制文件
2. 解析 Cookie 結構
3. 只提取 `x.com` 域名的 `auth_token` 和 `ct0`
4. 檢查有效期
5. 打包成 zip 供 Agent 使用

### Agent 使用方式

Agent 使用 **Bird CLI** 讀取書籤：
- 開源項目：https://github.com/yarrick/bird
- 輕量級 Twitter 客戶端
- 使用 Cookie 認證（不需要 API Key）
- 只支援讀取操作

### 為什麼安全

1. **最小權限原則**：
   - 只提取必要的 2 個 Cookie
   - 不包含密碼、Token、個人資料

2. **只讀設計**：
   - Bird CLI 本身不支援寫入操作
   - 即使想發推文也做不到

3. **有效期限制**：
   - Twitter 的 Cookies 有過期時間
   - 自動失效，不需要手動撤銷

---

## 📜 授權條款

本工具採用 **MIT License**

你可以：
- ✅ 自由使用
- ✅ 修改代碼
- ✅ 分享給他人
- ✅ 商業使用

---

## 🙏 鳴謝

感謝以下開源專案：
- [Bird CLI](https://github.com/yarrick/bird) - Twitter 命令列工具
- Safari Cookie Parser - Cookie 解析邏輯

---

**版本**: 1.0.0
**更新日期**: 2026-03-05
**支援平台**: macOS (Safari)
**維護者**: Twitter Bookmarks Skill Community
