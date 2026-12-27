#!/system/bin/sh
# Yxlan整合模块 启动器：安装并打开 CZeroX 主题复刻独立 App
MODDIR=${0%/*}
APK="$MODDIR/app/YxlanApp.apk"

if ! pm path com.yxlan.manager >/dev/null 2>&1; then
  [ -f "$APK" ] || { echo "找不到 $APK"; exit 1; }
  cp -f "$APK" /data/local/tmp/yxlan_app.apk 2>/dev/null
  chmod 644 /data/local/tmp/yxlan_app.apk 2>/dev/null
  if pm install -r /data/local/tmp/yxlan_app.apk >/dev/null 2>&1; then
    echo "已安装 Yxlan 独立 App"
  else
    echo "安装失败，请检查是否允许未知来源安装"
    rm -f /data/local/tmp/yxlan_app.apk 2>/dev/null
    exit 1
  fi
  rm -f /data/local/tmp/yxlan_app.apk 2>/dev/null
fi

am start -n com.yxlan.manager/.MainActivity >/dev/null 2>&1
echo "已启动 Yxlan"
exit 0
