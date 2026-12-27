#!/system/bin/sh
# KernelSU 启动钩子：显示时序修复逻辑由 Rust 守护 display_fixd 承担
MODDIR=${0%/*}
if [ -x "$MODDIR/display_fixd" ]; then
  nohup "$MODDIR/display_fixd" >/dev/null 2>&1 &
fi
exit 0
