#!/system/bin/sh
# Yxlan整合模块 post-fs-data：显示时序修复相位参数 + Uperf 崩溃恢复标志
MODDIR=${0%/*}

# 按 /data/adb/yxlan/modules.conf 跳过已关闭的子模块（缺省视为开启）
enabled() {
  ! grep -q "^$1=0$" /data/adb/yxlan/modules.conf 2>/dev/null
}

# ---------- 显示时序修复（原 display_fix/post-fs-data.sh，SurfaceFlinger 启动前）----------
if enabled display_fix; then
  resetprop debug.sf.late.sf.duration 13800000
  resetprop debug.sf.late.app.duration 10000000
  resetprop debug.sf.early.sf.duration 13800000
  resetprop debug.sf.early.app.duration 10000000
  resetprop debug.sf.earlyGl.sf.duration 13800000
  resetprop debug.sf.earlyGl.app.duration 13800000
  resetprop debug.sf.hwc.min.duration 8500000

  resetprop persist.vendor.disable_idle_fps true
  resetprop persist.vendor.disable_idle_fps.threshold 528

  # 144_fps 档 sf.duration 修正为 11.5ms
  resetprop debug.sf.144_fps.early.sf.duration 11500000
  resetprop debug.sf.144_fps.late.sf.duration 11500000
  resetprop debug.sf.144_fps.earlyGl.sf.duration 11500000

  echo "display_fix v9: 相位 13.8/10ms, 144档sf.duration 修正为11.5ms, idle fps 已关闭" > /dev/kmsg
fi

# ---------- Uperf 崩溃恢复（只跳过 Uperf 一次，不禁用整个整合模块）----------
if enabled uperf; then
  # 清理上次禁用/未执行 Uperf 时残留的 skip_once，避免再次开机被误跳过
  if [ -f "$MODDIR/uperf/flag/skip_once" ]; then
      rm -f "$MODDIR/uperf/flag/skip_once"
      true > "$MODDIR/uperf/flag/need_recuser"
  elif [ -f "$MODDIR/uperf/flag/need_recuser" ]; then
      rm -f "$MODDIR/uperf/flag/need_recuser"
      true > "$MODDIR/uperf/flag/skip_once"
  else
      true > "$MODDIR/uperf/flag/need_recuser"
  fi
fi
