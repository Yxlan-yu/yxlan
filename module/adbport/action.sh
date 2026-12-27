#!/system/bin/sh
# KernelSU 动作按钮：一键切换固定端口开关（逻辑在 adbportd）
MODDIR=${0%/*}
BIN="$MODDIR/adbportd"
CFG=${ADBPORT_CFG:-/data/adb/adbport}

if [ ! -x "$BIN" ]; then
  echo "找不到 adbportd（模块可能未正确安装）"
  exit 1
fi

E=$(cat "$CFG/enabled.txt" 2>/dev/null | tr -d ' \r\n')
case "$E" in 0) CUR=0 ;; *) CUR=1 ;; esac
P=$(cat "$CFG/port.txt" 2>/dev/null | tr -d ' \r\n')
case "$P" in ''|*[!0-9]*) P=5555 ;; esac
if [ "$P" -lt 1024 ] || [ "$P" -gt 65535 ]; then P=5555; fi
IP=$(ip -4 addr show wlan0 2>/dev/null | awk '/inet /{sub(/\/[0-9]+$/,"",$2); print $2; exit}')

if [ "$CUR" -eq 1 ]; then
  echo "【关闭固定端口 $P】"
  "$BIN" off >/dev/null 2>&1
  echo "已关闭，现在只能通过 USB 连接。"
  echo "要恢复：再点一次这个按钮（或在 WebUI 里点「开启」）。"
else
  echo "【开启固定端口 $P】"
  "$BIN" on >/dev/null 2>&1
  echo "已开启，adbd 正在重启（约 2 秒后监听）。"
  if [ -n "$IP" ]; then
    echo "电脑上执行：adb connect $IP:$P"
  else
    echo "手机当前没连 WiFi，连上后重新点一次确认。"
  fi
fi
