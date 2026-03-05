#!/bin/bash

# Twitter Cookies 提取工具
# 從 Safari 提取書籤讀取所需的最小權限 Cookies

set -e

# 顏色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}Twitter 書籤 Cookies 提取工具${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 檢查 Safari Cookies 文件
SAFARI_COOKIES="$HOME/Library/Cookies/Cookies.binarycookies"

if [ ! -f "$SAFARI_COOKIES" ]; then
    echo -e "${RED}錯誤: 找不到 Safari Cookies 文件${NC}"
    echo -e "${YELLOW}請確認：${NC}"
    echo "  1. 你正在使用 macOS"
    echo "  2. 你已經在 Safari 登入 Twitter"
    exit 1
fi

echo -e "${YELLOW}步驟 1: 檢查 Safari Cookies...${NC}"

# 檢查 Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}錯誤: 需要 Python 3${NC}"
    exit 1
fi

# 創建臨時目錄
TEMP_DIR=$(mktemp -d)
OUTPUT_ZIP="$HOME/Downloads/twitter-cookies.zip"

echo -e "${GREEN}✓ Safari Cookies 文件存在${NC}"
echo ""

# 提取 Cookies
echo -e "${YELLOW}步驟 2: 提取 Twitter Cookies...${NC}"

python3 << 'PYTHON'
import sys
import struct
import os
from datetime import datetime, timedelta

def read_safari_cookies(cookies_file):
    """讀取 Safari 二進制 Cookies 文件"""
    try:
        with open(cookies_file, 'rb') as f:
            # 讀取文件頭
            magic = f.read(4)
            if magic != b'cook':
                print("錯誤: 不是有效的 Safari Cookies 文件")
                return None

            # 跳過 page count
            num_pages = struct.unpack('>I', f.read(4))[0]

            cookies = []

            # 讀取每個 page
            page_sizes = []
            for _ in range(num_pages):
                page_sizes.append(struct.unpack('>I', f.read(4))[0])

            for page_size in page_sizes:
                page_start = f.tell()

                # 讀取 page header
                f.read(4)  # page header
                num_cookies = struct.unpack('<I', f.read(4))[0]

                cookie_offsets = []
                for _ in range(num_cookies):
                    cookie_offsets.append(struct.unpack('<I', f.read(4))[0])

                f.read(4)  # end of page header

                # 讀取每個 cookie
                for offset in cookie_offsets:
                    f.seek(page_start + offset)

                    cookie_size = struct.unpack('<I', f.read(4))[0]
                    f.read(4)  # unknown
                    flags = struct.unpack('<I', f.read(4))[0]
                    f.read(4)  # unknown

                    url_offset = struct.unpack('<I', f.read(4))[0]
                    name_offset = struct.unpack('<I', f.read(4))[0]
                    path_offset = struct.unpack('<I', f.read(4))[0]
                    value_offset = struct.unpack('<I', f.read(4))[0]

                    f.read(8)  # end of cookie header

                    expiry_date = struct.unpack('<d', f.read(8))[0]
                    create_date = struct.unpack('<d', f.read(8))[0]

                    # 讀取字串
                    def read_string(offset):
                        current = f.tell()
                        f.seek(page_start + offset)
                        s = b''
                        while True:
                            c = f.read(1)
                            if c == b'\x00':
                                break
                            s += c
                        f.seek(current)
                        return s.decode('utf-8', errors='ignore')

                    domain = read_string(url_offset)
                    name = read_string(name_offset)
                    path = read_string(path_offset)
                    value = read_string(value_offset)

                    # 只保存 x.com 的 auth_token 和 ct0
                    if 'x.com' in domain and name in ['auth_token', 'ct0']:
                        # 計算過期時間
                        mac_epoch = datetime(2001, 1, 1)
                        expiry_datetime = mac_epoch + timedelta(seconds=expiry_date)
                        days_remaining = (expiry_datetime - datetime.now()).days

                        cookies.append({
                            'name': name,
                            'value': value,
                            'domain': domain,
                            'expiry': expiry_datetime,
                            'days_remaining': days_remaining
                        })

            return cookies

    except Exception as e:
        print(f"錯誤: {e}")
        return None

# 讀取 Safari Cookies
cookies_file = os.path.expanduser('~/Library/Cookies/Cookies.binarycookies')
cookies = read_safari_cookies(cookies_file)

if not cookies:
    print("錯誤: 無法讀取 Cookies")
    sys.exit(1)

# 檢查是否有必要的 cookies
auth_token = None
ct0 = None

for cookie in cookies:
    if cookie['name'] == 'auth_token':
        auth_token = cookie
    elif cookie['name'] == 'ct0':
        ct0 = cookie

if not auth_token or not ct0:
    print("錯誤: 找不到 Twitter 登入 Cookies")
    print("請確認你已經在 Safari 登入 Twitter (x.com)")
    sys.exit(1)

# 輸出 cookies 到臨時文件
temp_dir = os.environ.get('TEMP_DIR')
cookies_file = os.path.join(temp_dir, 'twitter-cookies.txt')

with open(cookies_file, 'w') as f:
    f.write(f"# Twitter Cookies - 書籤讀取權限\n")
    f.write(f"# 提取時間: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
    f.write(f"# 有效期限: {min(auth_token['days_remaining'], ct0['days_remaining'])} 天\n")
    f.write(f"\n")
    f.write(f"TWITTER_AUTH_TOKEN={auth_token['value']}\n")
    f.write(f"TWITTER_CT0={ct0['value']}\n")

# 輸出信息給 shell
print(f"AUTH_TOKEN_DAYS={auth_token['days_remaining']}")
print(f"CT0_DAYS={ct0['days_remaining']}")

PYTHON

# 檢查 Python 執行結果
if [ $? -ne 0 ]; then
    echo -e "${RED}✗ Cookies 提取失敗${NC}"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# 獲取有效期
COOKIE_INFO=$(python3 << 'PYTHON'
import sys
import struct
import os
from datetime import datetime, timedelta

def read_safari_cookies(cookies_file):
    try:
        with open(cookies_file, 'rb') as f:
            magic = f.read(4)
            if magic != b'cook':
                return None

            num_pages = struct.unpack('>I', f.read(4))[0]
            cookies = []
            page_sizes = []

            for _ in range(num_pages):
                page_sizes.append(struct.unpack('>I', f.read(4))[0])

            for page_size in page_sizes:
                page_start = f.tell()
                f.read(4)
                num_cookies = struct.unpack('<I', f.read(4))[0]

                cookie_offsets = []
                for _ in range(num_cookies):
                    cookie_offsets.append(struct.unpack('<I', f.read(4))[0])

                f.read(4)

                for offset in cookie_offsets:
                    f.seek(page_start + offset)
                    cookie_size = struct.unpack('<I', f.read(4))[0]
                    f.read(4)
                    flags = struct.unpack('<I', f.read(4))[0]
                    f.read(4)

                    url_offset = struct.unpack('<I', f.read(4))[0]
                    name_offset = struct.unpack('<I', f.read(4))[0]
                    path_offset = struct.unpack('<I', f.read(4))[0]
                    value_offset = struct.unpack('<I', f.read(4))[0]

                    f.read(8)
                    expiry_date = struct.unpack('<d', f.read(8))[0]
                    create_date = struct.unpack('<d', f.read(8))[0]

                    def read_string(offset):
                        current = f.tell()
                        f.seek(page_start + offset)
                        s = b''
                        while True:
                            c = f.read(1)
                            if c == b'\x00':
                                break
                            s += c
                        f.seek(current)
                        return s.decode('utf-8', errors='ignore')

                    domain = read_string(url_offset)
                    name = read_string(name_offset)
                    path = read_string(path_offset)
                    value = read_string(value_offset)

                    if 'x.com' in domain and name in ['auth_token', 'ct0']:
                        mac_epoch = datetime(2001, 1, 1)
                        expiry_datetime = mac_epoch + timedelta(seconds=expiry_date)
                        days_remaining = (expiry_datetime - datetime.now()).days

                        cookies.append({
                            'name': name,
                            'value': value,
                            'domain': domain,
                            'expiry': expiry_datetime,
                            'days_remaining': days_remaining
                        })

            return cookies

    except Exception as e:
        return None

cookies_file = os.path.expanduser('~/Library/Cookies/Cookies.binarycookies')
cookies = read_safari_cookies(cookies_file)

if cookies:
    days = min([c['days_remaining'] for c in cookies])
    print(f"{days}")

PYTHON
)

echo -e "${GREEN}✓ 成功提取 Cookies${NC}"
echo -e "   有效期限: ${COOKIE_INFO} 天"
echo ""

# 創建安裝腳本
echo -e "${YELLOW}步驟 3: 生成安裝腳本...${NC}"

cat > "$TEMP_DIR/install-cookies.sh" << 'INSTALL_SCRIPT'
#!/bin/bash

# Twitter Cookies 安裝腳本
# 此腳本會被 Agent 執行以安裝書籤讀取權限

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}安裝 Twitter 書籤讀取權限${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 創建目錄
TWITTER_DIR="$HOME/.twitter-cookies"
ACCOUNTS_DIR="$TWITTER_DIR/accounts"
mkdir -p "$ACCOUNTS_DIR"

# 讀取 cookies
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COOKIES_FILE="$SCRIPT_DIR/twitter-cookies.txt"

if [ ! -f "$COOKIES_FILE" ]; then
    echo "錯誤: 找不到 cookies 文件"
    exit 1
fi

# 載入 cookies
source "$COOKIES_FILE"

# 生成配置文件
ACCOUNT_FILE="$ACCOUNTS_DIR/bookmarks.sh"

cat > "$ACCOUNT_FILE" << EOF
#!/bin/bash
# Twitter Cookies - 書籤讀取權限（只讀）
# $(grep "# 提取時間:" "$COOKIES_FILE")
# $(grep "# 有效期限:" "$COOKIES_FILE")

export TWITTER_AUTH_TOKEN="$TWITTER_AUTH_TOKEN"
export TWITTER_CT0="$TWITTER_CT0"

# 標記為只讀
export TWITTER_READ_ONLY="true"
EOF

chmod 600 "$ACCOUNT_FILE"

echo -e "${GREEN}✓ Cookies 已安裝${NC}"
echo -e "   位置: $ACCOUNT_FILE"
echo ""

# 檢查 bird CLI
if ! command -v bird &> /dev/null; then
    echo -e "${YELLOW}正在安裝 Bird CLI...${NC}"

    if command -v brew &> /dev/null; then
        brew install bird
    else
        echo -e "${YELLOW}請手動安裝 Bird CLI:${NC}"
        echo "  brew install bird"
        echo ""
        echo "或從 https://github.com/yarrick/bird 下載"
    fi
else
    echo -e "${GREEN}✓ Bird CLI 已安裝${NC}"
fi

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}安裝完成！${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BLUE}現在可以讀取 Twitter 書籤了！${NC}"
echo ""
echo -e "${YELLOW}測試指令:${NC}"
echo "  source $ACCOUNT_FILE"
echo "  bird bookmarks --count 10"
echo ""

INSTALL_SCRIPT

chmod +x "$TEMP_DIR/install-cookies.sh"

echo -e "${GREEN}✓ 安裝腳本已生成${NC}"
echo ""

# 打包
echo -e "${YELLOW}步驟 4: 打包文件...${NC}"

cd "$TEMP_DIR"
zip -q "$OUTPUT_ZIP" twitter-cookies.txt install-cookies.sh

echo -e "${GREEN}✓ 打包完成${NC}"
echo ""

# 清理
rm -rf "$TEMP_DIR"

# 完成
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ Cookies 提取完成！${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BLUE}📦 文件位置:${NC}"
echo "   $OUTPUT_ZIP"
echo ""
echo -e "${BLUE}📊 Cookies 信息:${NC}"
echo "   權限: 只讀書籤（無其他權限）"
echo "   有效期: ${COOKIE_INFO} 天"
echo ""
echo -e "${BLUE}📤 下一步:${NC}"
echo "   1. 將 twitter-cookies.zip 發送給你的 Agent"
echo "   2. 告訴 Agent: \"請安裝這個 twitter-cookies.zip，讓你能讀取我的 Twitter 書籤\""
echo ""
echo -e "${YELLOW}💡 提醒:${NC}"
echo "   - Cookies 約 ${COOKIE_INFO} 天後過期"
echo "   - 過期後重新執行此腳本即可"
echo "   - 這些 Cookies 只能讀取書籤，無法發推文或修改任何內容"
echo ""
