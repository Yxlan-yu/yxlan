#!/system/bin/sh
# Yxlan整合模块 安装脚本
SKIPUNZIP=0
ui_print "- Yxlan整合模块 安装中"

# 覆盖安装时保留 Shizuku 用户配置（config.conf 位于模块目录内）
BAK=/data/adb/yxlan_backup
if [ -f /data/adb/modules/yxlan/shizuku/config.conf ]; then
  mkdir -p "$BAK" 2>/dev/null
  cp -f /data/adb/modules/yxlan/shizuku/config.conf "$BAK/config.conf" 2>/dev/null
fi

set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in "$MODPATH/post-fs-data.sh" "$MODPATH/service.sh" "$MODPATH/boot-completed.sh" \
         "$MODPATH/uninstall.sh" "$MODPATH/customize.sh" "$MODPATH/action.sh" \
         "$MODPATH/adbport/"*.sh "$MODPATH/charge/"*.sh "$MODPATH/shizuku/"*.sh \
         "$MODPATH/display_fix/"*.sh "$MODPATH/mem/"*.sh \
         "$MODPATH/uperf/service.sh" "$MODPATH/uperf/script/"*.sh; do
  [ -f "$f" ] && set_perm "$f" 0 0 0755
done
for b in "$MODPATH/yxlan-ctl" "$MODPATH/adbport/adbportd" \
         "$MODPATH/charge/turbo-charge" "$MODPATH/display_fix/display_fixd" \
         "$MODPATH/shizuku/shizukud" "$MODPATH/mem/uperf-mem" \
         "$MODPATH/uperf/bin/uperf" "$MODPATH/uperf/bin/busybox/busybox"; do
  [ -f "$b" ] && set_perm "$b" 0 0 0755
done

# 读取一次音量键：音量+=0，音量-=1，20 秒无操作=2
vol_key() {
  getevent -qlc 1 >/dev/null 2>&1
  end=$(( $(date +%s) + 20 ))
  while [ "$(date +%s)" -lt "$end" ]; do
    k=$(getevent -qlc 1 2>/dev/null | awk '/KEY_VOLUMEUP/ && /DOWN/ {print "UP"; exit} /KEY_VOLUMEDOWN/ && /DOWN/ {print "DOWN"; exit}')
    case "$k" in
      UP) return 0 ;;
      DOWN) return 1 ;;
    esac
    sleep 0.1 2>/dev/null
  done
  return 2
}

# 安装时选择要开启的子模块：选项 1 全部开启，往下依次选择各子模块
CFG=/data/adb/yxlan/modules.conf
mkdir -p /data/adb/yxlan 2>/dev/null
rm -f "$CFG" 2>/dev/null
ui_print "- 选择要开启的子模块"
ui_print "- 音量+ 是 / 音量- 否（20 秒无操作按 是）"
ui_print "- [1] 全部开启？"
vol_key
case $? in
  1)
    idx=2
    "$MODPATH/yxlan-ctl" list | while IFS='|' read -r key label; do
      [ -n "$key" ] || continue
      ui_print "- [$idx] 开启 $label？"
      vol_key
      if [ $? -eq 1 ]; then
        printf '%s=0\n' "$key" >> "$CFG"
      else
        printf '%s=1\n' "$key" >> "$CFG"
      fi
      idx=$((idx + 1))
    done
    ;;
  *)
    ui_print "- 已选择全部开启"
    "$MODPATH/yxlan-ctl" list | while IFS='|' read -r key label; do
      [ -n "$key" ] && printf '%s=1\n' "$key" >> "$CFG"
    done
    ;;
esac

if [ -f "$BAK/config.conf" ] && [ -f "$MODPATH/shizuku/config.conf" ]; then
  cp -f "$BAK/config.conf" "$MODPATH/shizuku/config.conf" 2>/dev/null
  ui_print "- 已保留 Shizuku 配置"
fi
rm -rf "$BAK" 2>/dev/null

# 充电数据目录与初始配置（全新安装时必须有 option.txt，否则守护退回 50A 默认值）
mkdir -p /data/adb/adbport /data/adb/turbo-charge 2>/dev/null
[ -f /data/adb/adbport/port.txt ] || printf '5555\n' > /data/adb/adbport/port.txt 2>/dev/null
[ -f /data/adb/adbport/enabled.txt ] || printf '1\n' > /data/adb/adbport/enabled.txt 2>/dev/null
[ -f /data/adb/turbo-charge/option.txt ] || cp -f "$MODPATH/charge/option.txt" /data/adb/turbo-charge/option.txt 2>/dev/null
[ -f /data/adb/turbo-charge/bypass_charge.txt ] || cp -f "$MODPATH/charge/bypass_charge.txt" /data/adb/turbo-charge/bypass_charge.txt 2>/dev/null
[ -f /data/adb/turbo-charge/option.txt.bak ] || cp -f "$MODPATH/charge/option.txt" /data/adb/turbo-charge/option.txt.bak 2>/dev/null

# Uperf 引擎配置（全新安装时部署，覆盖安装保留用户已有配置）
mkdir -p /sdcard/Android/yc/uperf 2>/dev/null
[ -f /sdcard/Android/yc/uperf/uperf.json ] || cp -f "$MODPATH/uperf/config/uperf.json" /sdcard/Android/yc/uperf/uperf.json 2>/dev/null
[ -f /sdcard/Android/yc/uperf/perapp_powermode.txt ] || cp -f "$MODPATH/uperf/config/perapp_powermode.txt" /sdcard/Android/yc/uperf/perapp_powermode.txt 2>/dev/null

for m in adbport turbo-charge shizuku_keep display_fix uperf; do
  d="/data/adb/modules/$m"
  if [ -d "$d" ] && [ ! -f "$d/disable" ]; then
    touch "$d/disable" 2>/dev/null
    ui_print "- 已禁用旧模块 $m，避免与整合模块冲突"
  fi
done

# 独立 App（CZeroX 主题复刻客户端）：安装后自动生成桌面启动图标
APK="$MODPATH/app/YxlanApp.apk"
if [ -f "$APK" ]; then
  cp -f "$APK" /data/local/tmp/yxlan_app.apk 2>/dev/null
  chmod 644 /data/local/tmp/yxlan_app.apk 2>/dev/null
  if pm install -r /data/local/tmp/yxlan_app.apk >/dev/null 2>&1; then
    ui_print "- 已安装 Yxlan 独立 App（桌面图标）"
  else
    ui_print "- 独立 App 未自动安装，可在模块页点击「操作」重试"
  fi
  rm -f /data/local/tmp/yxlan_app.apk 2>/dev/null
fi

ui_print "- Yxlan整合模块 安装完成，重启后生效"
