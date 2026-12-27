#!/system/bin/sh
# KernelSU boot-completed 钩子：确保 shizukud 守护在跑，按需模式不主动拉服务
MODDIR=${0%/*}
BIN="$MODDIR/shizukud"
[ -x "$BIN" ] && "$BIN" --boot >/dev/null 2>&1 &
exit 0
