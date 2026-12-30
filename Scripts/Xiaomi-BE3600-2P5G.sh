#!/usr/bin/env bash
# Xiaomi BE3600 2.5G (RD15) 设备注入：仅在本设备编译时调用
set -e

WS="$GITHUB_WORKSPACE"
DEV="$WS/Device/Xiaomi-BE3600-2P5G"

# 1. 注入真机兼容 DTS（stock / merged）
mkdir -p "$WS/target/linux/qualcommbe/dts"
cp -f "$DEV/dts/ipq5332-xiaomi-be3600-2p5g.dts" "$WS/target/linux/qualcommbe/dts/"
cp -f "$DEV/dts/ipq5332-xiaomi-be3600-2p5g-merged.dts" "$WS/target/linux/qualcommbe/dts/"

# 2. 注入真机驱动补丁（YT9215S DSA + ath12k 低内存；内核 6.18）
mkdir -p "$WS/target/linux/qualcommbe/patches-6.18" \
         "$WS/package/kernel/mac80211/patches/ath12k"
cp -f "$DEV/patches-6.18/"*.patch "$WS/target/linux/qualcommbe/patches-6.18/"
cp -f "$DEV/ath12k-patches/"*.patch "$WS/package/kernel/mac80211/patches/ath12k/"

# 3. 设备内核选项（YT9215S DSA + PWM LED）
CFG="$WS/target/linux/qualcommbe/ipq53xx/config-default"
for opt in CONFIG_NET_DSA_YT921X=y CONFIG_NET_DSA_TAG_YT921X=y CONFIG_LEDS_PWM=y; do
    grep -q "^$opt$" "$CFG" || echo "$opt" >> "$CFG"
done

# 4. 网络设备映射（YT9215S 3×1G LAN）
NET="$WS/target/linux/qualcommbe/ipq53xx/base-files/etc/board.d/02_network"
if ! grep -q 'xiaomi,rd15)' "$NET"; then
    python3 - "$NET" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
anchor = '\tipq53xx_setup_interfaces()\n'
assert anchor in s, '02_network anchor missing'
add = '\txiaomi,rd15)\n\t\tucidef_set_interface_lan "lan1 lan2 lan3"\n\t\t;;\n'
s = s.replace(anchor, anchor + add, 1)
open(p, 'w', encoding='utf-8').write(s)
PYEOF
fi

# 5. ath12k 校准数据（ART 0x11800 / 0x12800）
CAL="$WS/target/linux/qualcommbe/ipq53xx/base-files/etc/hotplug.d/firmware/12-ath12k-caldata"
if [ -f "$CAL" ] && ! grep -q 'xiaomi,rd15)' "$CAL"; then
    python3 - "$CAL" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
assert 'gl.inet,gl-be3600)' in s, 'caldata anchor missing'
s = s.replace('gl.inet,gl-be3600)', 'gl.inet,gl-be3600|\\\n\txiaomi,rd15)')
open(p, 'w', encoding='utf-8').write(s)
PYEOF
fi

# 6. ipq53xx.mk 设备定义
MK="$WS/target/linux/qualcommbe/image/ipq53xx.mk"
if ! grep -q 'TARGET_DEVICES += xiaomi_be3600_2p5g' "$MK"; then
    cat "$DEV/ipq53xx.be3600.mk" >> "$MK"
fi

echo "Xiaomi BE3600 2.5G (RD15) device injection done (stock + merged)"
