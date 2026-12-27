#!/system/bin/sh
# Yxlan整合模块 启动脚本：ADB 无线端口 / 充电加速 / Shizuku 常驻 / 显示时序修复 / Uperf Game Turbo
MODDIR=${0%/*}

mkdir -p /data/adb/adbport /data/adb/turbo-charge 2>/dev/null

# 1) ADB 无线端口管理（内部会等开机完成、设置端口并启动掉线监控）
nohup sh "$MODDIR/adbport/service.sh" >/dev/null 2>&1 &

# 2) 充电加速（内部会等开机动画结束并启动 Rust 服务 + 8080 WebUI）
nohup sh "$MODDIR/charge/service.sh" >/dev/null 2>&1 &

# 3) Shizuku 常驻守护（service.sh 会自行 setsid 脱离）
sh "$MODDIR/shizuku/service.sh" >/dev/null 2>&1 </dev/null &

# 4) 显示时序修复（观测、残留纠正、热控看门狗；分身切换已独立为 mem 组件）
nohup sh "$MODDIR/display_fix/service.sh" >/dev/null 2>&1 &

# 5) 内存释放与手机分身系统切换（独立组件，不依赖 Uperf 引擎）
nohup sh "$MODDIR/mem/service.sh" >/dev/null 2>&1 &

# 6) Uperf Game Turbo（引擎）
nohup sh "$MODDIR/uperf/service.sh" >/dev/null 2>&1 &

exit 0
