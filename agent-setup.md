# Agent 安裝指南

當用戶發送 `twitter-cookies.zip` 給你時，按照以下步驟安裝：

---

## 🤖 Agent 安裝步驟

### 1. 接收文件

用戶會發送 `twitter-cookies.zip` 給你（通常透過 Telegram 或其他方式）

### 2. 找到文件

檢查下載位置：
```bash
# Telegram 下載位置
ls ~/Downloads/twitter-cookies.zip

# 或者搜尋
find ~ -name "twitter-cookies.zip" -type f 2>/dev/null | head -5
```

### 3. 解壓縮

```bash
COOKIE_ZIP=$(find ~ -name "twitter-cookies.zip" -type f 2>/dev/null | head -1)
TEMP_DIR=$(mktemp -d)
unzip -q "$COOKIE_ZIP" -d "$TEMP_DIR"
```

### 4. 執行安裝腳本

```bash
cd "$TEMP_DIR"
bash install-cookies.sh
```

### 5. 驗證安裝

```bash
# 載入 cookies
source ~/.twitter-cookies/accounts/bookmarks.sh

# 測試讀取書籤
bird bookmarks --count 5
```

如果顯示書籤內容，表示安裝成功！

---

## 📖 使用書籤功能

安裝完成後，你可以：

### 讀取最近書籤

```bash
source ~/.twitter-cookies/accounts/bookmarks.sh
bird bookmarks --count 20
```

### 分析書籤內容

用 Python 或其他工具處理書籤數據：

```python
import subprocess
import re

# 讀取書籤
result = subprocess.run(
    ['bird', 'bookmarks', '--count', '50'],
    capture_output=True,
    text=True,
    env={**os.environ, **{
        'TWITTER_AUTH_TOKEN': 'xxx',
        'TWITTER_CT0': 'xxx'
    }}
)

bookmarks = result.stdout
# 處理書籤數據...
```

### 檢查 Cookies 有效期

```bash
cat ~/.twitter-cookies/accounts/bookmarks.sh | grep "有效期限"
```

---

## 🔧 常見問題

### Q: 如果 Cookies 過期了怎麼辦？

告訴用戶：
```
你的 Twitter Cookies 已過期。請重新執行提取腳本：
1. 在 Safari 確認已登入 Twitter
2. 執行 extract-twitter-cookies.sh
3. 將新的 twitter-cookies.zip 發送給我
```

### Q: 如何知道 Cookies 何時過期？

檢查配置文件：
```bash
cat ~/.twitter-cookies/accounts/bookmarks.sh
```

會顯示：
```
# 有效期限: 7 天
```

### Q: 讀取書籤失敗怎麼辦？

可能原因：
1. Cookies 過期 → 請用戶重新提取
2. Bird CLI 未安裝 → 執行 `brew install bird`
3. 網路問題 → 檢查網路連線

---

## 🎯 建議的用戶互動

### 當用戶發送 cookies 時：

```
收到！我正在安裝 Twitter 書籤讀取權限...

✓ Cookies 已安裝
✓ Bird CLI 已就緒
✓ 有效期限: 7 天

安裝完成！現在我可以讀取你的 Twitter 書籤了。

你可以要求我：
• 顯示最近的書籤
• 分析書籤內容
• 找特定主題的書籤
• 將書籤分類整理
```

### 當 Cookies 即將過期時：

```
提醒：你的 Twitter Cookies 還有 1 天就要過期了。

請重新提取 Cookies：
1. 在 Safari 確認已登入 Twitter
2. 執行 extract-twitter-cookies.sh
3. 將新的 twitter-cookies.zip 發送給我
```

---

## 🔒 安全提醒

**重要**：不要將用戶的 Cookies 儲存到任何外部服務或日誌中！

- ✅ 只儲存在本地 `~/.twitter-cookies/`
- ✅ 文件權限設為 600（只有用戶可讀寫）
- ✅ 定期提醒用戶 Cookies 有效期
- ❌ 不要記錄 Cookies 內容到日誌
- ❌ 不要上傳到任何雲端服務
- ❌ 不要分享給其他人

---

## 📊 進階功能範例

### 書籤分類器

```python
def categorize_bookmarks():
    """將書籤分為推文素材和學習資料"""
    # 讀取書籤
    bookmarks = get_bookmarks(count=50)

    tweet_materials = []
    learning_materials = []

    for bookmark in bookmarks:
        # 根據關鍵詞分類
        if contains_opinion_keywords(bookmark):
            tweet_materials.append(bookmark)
        elif contains_tutorial_keywords(bookmark):
            learning_materials.append(bookmark)

    return tweet_materials, learning_materials
```

### 主題搜尋

```python
def search_bookmarks_by_topic(topic):
    """搜尋特定主題的書籤"""
    bookmarks = get_bookmarks(count=100)

    results = [
        b for b in bookmarks
        if topic.lower() in b['content'].lower()
    ]

    return results
```

---

**版本**: 1.0.0
**更新日期**: 2026-03-05
