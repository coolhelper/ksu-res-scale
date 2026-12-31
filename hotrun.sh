#!/system/bin/sh
# 热安装：通过 customize.sh 的 MODULE_HOT_RUN_SCRIPT 立即执行一次
MODDIR=${0%/*}
sh "$MODDIR/apply.sh" hot
