#!/bin/bash
# Mac 一鍵啟動:雙擊此檔即可。
# 第一次使用: 在終端機執行 chmod +x start_Total-Return-Analyzer.command 讓它可執行,
# 然後對檔案按右鍵 → 打開 → 打開 (繞過 Gatekeeper 警告),之後就可直接雙擊。

cd "$(dirname "$0")"

# 優先用 python3,找不到再試 python
if command -v python3 >/dev/null 2>&1; then
    PY=python3
elif command -v python >/dev/null 2>&1; then
    PY=python
else
    echo "找不到 Python。請到 https://www.python.org/downloads/ 下載安裝 Python 3.9+。"
    echo "安裝完後再雙擊此檔。"
    read -n 1 -s -r -p "按任意鍵關閉..."
    exit 1
fi

# requests 第一次執行會自動裝 (若沒裝)
if ! $PY -c "import requests" >/dev/null 2>&1; then
    echo "首次執行,安裝 requests 套件..."
    $PY -m pip install --user requests || {
        echo "安裝失敗。請手動執行: $PY -m pip install requests"
        read -n 1 -s -r -p "按任意鍵關閉..."
        exit 1
    }
fi

exec $PY server.py
