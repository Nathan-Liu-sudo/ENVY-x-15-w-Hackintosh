#!/bin/bash
# 黑苹果睡眠自动唤醒修复脚本
# 诊断结果：系统每 56 秒被 GLAN XDCI（USB 有线网卡 AX88179A）触发暗唤醒
#           Power Nap + 网络唤醒 + 定时唤醒均处于开启状态
# 用法：双击本文件，输入管理员密码即可

clear
echo "================================================"
echo "  黑苹果睡眠自动唤醒修复"
echo "================================================"
echo ""
echo "诊断：系统每约 56 秒被 USB 有线网卡触发暗唤醒"
echo "      （日志原因：GLAN XDCI）"
echo "      同时 Power Nap、网络唤醒、定时唤醒均开启"
echo ""
echo "本脚本将关闭这些唤醒源，不需要改 EFI、不需要重启"
echo ""

# 先验证 sudo 权限
echo "请输入管理员密码（输入时不显示字符，输完按回车）："
sudo -v
if [ $? -ne 0 ]; then
    echo ""
    echo "密码验证失败，已取消。请重新双击运行。"
    exit 1
fi

echo ""
echo "------------------------------------------------"
echo "[1/5] 关闭 Power Nap（睡眠时的后台任务唤醒）..."
sudo pmset -a powernap 0

echo "[2/5] 关闭网络唤醒 Wake on LAN..."
sudo pmset -a womp 0

echo "[3/5] 关闭邻近设备唤醒..."
sudo pmset -a proximitywake 0

echo "[4/5] 关闭 TCP Keep Alive（网络保活唤醒）..."
sudo pmset -a tcpkeepalive 0

echo "[5/5] 取消所有定时唤醒计划..."
sudo pmset repeat cancel

echo ""
echo "------------------------------------------------"
echo "修改后的关键设置（应为 0）："
pmset -g custom | grep -E "powernap|womp|proximitywake|tcpkeepalive"
echo ""
echo "定时唤醒计划（应为空）："
pmset -g sched
echo ""
echo "================================================"
echo "完成。现在让机器睡眠 5 分钟测试。"
echo ""
echo "检查是否还在自动唤醒，在终端运行："
echo "  pmset -g log | grep -E 'DarkWake|Wake from' | tail -20"
echo ""
echo "如需还原全部设置，在终端运行："
echo "  sudo pmset -a powernap 1 womp 1 proximitywake 1 tcpkeepalive 1"
echo "================================================"
