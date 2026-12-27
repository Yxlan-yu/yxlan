#!/system/bin/sh
# KernelSU 启动钩子：Shizuku 常驻守护与 WebUI 后端由 Rust 二进制 shizukud 承担
MODDIR=${0%/*}
BIN="$MODDIR/shizukud"
if [ -x "$BIN" ]; then
  ( cd /data/local/tmp && setsid "$BIN" --guard >/dev/null 2>&1 </dev/null ) &
fi
exit 0
