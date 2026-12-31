#!/system/bin/sh
# 系统启动完毕后以服务模式运行（此时 WindowManager 已就绪）
MODDIR=${0%/*}
sh "$MODDIR/apply.sh" boot
