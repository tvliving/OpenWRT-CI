#!/usr/bin/env bash
# Xiaomi BE3600 2.5G (RD15) 设备注入：仅在本设备编译时调用
# 调用时机：WRT-CORE Custom Packages 步骤，工作目录为 ./wrt/
set -e

DEV="$GITHUB_WORKSPACE/Device/Xiaomi-BE3600-2P5G"

echo "== Xiaomi BE3600 2.5G (RD15): 注入设备支持 =="

# 1. 注入真机兼容 DTS（stock / merged）
mkdir -p target/linux/qualcommbe/dts
cp -f "$DEV/dts/ipq5332-xiaomi-be3600-2p5g.dts" target/linux/qualcommbe/dts/
cp -f "$DEV/dts/ipq5332-xiaomi-be3600-2p5g-merged.dts" target/linux/qualcommbe/dts/

# 2. 注入真机驱动补丁（YT9215S DSA + ath12k 低内存；内核 6.18）
mkdir -p target/linux/qualcommbe/patches-6.18 \
         package/kernel/mac80211/patches/ath12k
cp -f "$DEV/patches-6.18/"*.patch target/linux/qualcommbe/patches-6.18/
cp -f "$DEV/ath12k-patches/"*.patch package/kernel/mac80211/patches/ath12k/

# 3. 设备内核选项（YT9215S DSA + PWM LED）
CFG="target/linux/qualcommbe/ipq53xx/config-default"
for opt in CONFIG_NET_DSA_YT921X=y CONFIG_NET_DSA_TAG_YT921X=y CONFIG_LEDS_PWM=y; do
    grep -q "^$opt$" "$CFG" || echo "$opt" >> "$CFG"
done

# 4. 网络设备映射（YT9215S 3×1G LAN）
NET="target/linux/qualcommbe/ipq53xx/base-files/etc/board.d/02_network"
if ! grep -q 'xiaomi,rd15)' "$NET"; then
    python3 - "$NET" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
anchor = 'ipq53xx_setup_interfaces()\n{\n\tlocal board="$1"\n\n\tcase "$board" in\n'
assert anchor in s, '02_network anchor missing'
add = '\txiaomi,rd15)\n\t\tucidef_set_interface_lan "lan1 lan2 lan3"\n\t\t;;\n'
s = s.replace(anchor, anchor + add, 1)
open(p, 'w', encoding='utf-8').write(s)
PYEOF
fi

# 5. ath12k 校准数据（真机 /lib/firmware 与 0:ART 字节比对确认）
#    2.4G AHB: ART 0x1000, 0xf800 (63488)
#    5G QCN6432: ART 0x12800, 0x18800 (100352)
CAL="target/linux/qualcommbe/ipq53xx/base-files/etc/hotplug.d/firmware/12-ath12k-caldata"
if [ -f "$CAL" ] && ! grep -q 'xiaomi,rd15)' "$CAL"; then
    python3 - "$CAL" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
add_ahb = '''\txiaomi,rd15)
\t\tcaldata_extract "0:art" 0x1000 0xf800
\t\t;;
'''
a1 = '"ath12k/IPQ5332/hw1.0/cal-ahb-c000000.wifi.bin")\n\tcase "$board" in\n'
assert a1 in s, 'caldata AHB anchor missing'
s = s.replace(a1, a1 + add_ahb, 1)
add_qcn = '''"ath12k/QCN6432/hw1.0/cal-ahb-soc@0:wifi-qcn6432.bin")
\tcase "$board" in
\txiaomi,rd15)
\t\tcaldata_extract "0:art" 0x12800 0x18800
\t\t;;
\tesac
\t;;
'''
a2 = '*)\n\texit 1\n\t;;\n'
assert a2 in s, 'caldata default anchor missing'
s = s.replace(a2, add_qcn + a2, 1)
a3 = '"ath12k/QCN9274/hw2.0/cal-pci-0001:01:00.0.bin")\n\tcase "$board" in\n'
if a3 in s:
    s = s.replace(a3, a3 + '\txiaomi,rd15)\n\t\tcaldata_extract "0:art" 0x12800 0x18800\n\t\t;;\n', 1)
open(p, 'w', encoding='utf-8').write(s)
PYEOF
fi

# 6. ipq53xx.mk 设备定义
MK="target/linux/qualcommbe/image/ipq53xx.mk"
if ! grep -q 'TARGET_DEVICES += xiaomi_be3600_2p5g' "$MK"; then
    cat "$DEV/ipq53xx.be3600.mk" >> "$MK"
fi

echo "Xiaomi BE3600 2.5G (RD15) device injection done (stock + merged)"
