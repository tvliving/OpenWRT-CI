#!/bin/bash
# Xiaomi BE6500 Pro（IPQ5332/AP-MI01.2 + QCA8386 + QCN9224，512MiB NAND）设备支持注入
# 真机参数：/proc/device-tree + /proc/mtd + APPSBLENV
#   - 默认分区（stock）：rootfs 45 MiB 双槽，分区表来自 SMEM/MIBIB
#   - 合并大分区（merged）：fixed-partitions 把 rootfs 扩到 0x01540000..0x20000000
# 调用时机：WRT-CORE 的 Custom Packages 步骤（feeds 安装后、defconfig 前）
# 幂等：DTS 直接覆写、ipq53xx.mk 按 Device 名判重

set -e

echo "== Xiaomi BE6500 Pro: 注入设备支持 =="

mkdir -p target/linux/qualcommbe/dts

#1) 默认分区 DTS
cat > target/linux/qualcommbe/dts/ipq5332-be6500-pro.dts <<'DTS_STOCK_EOF'
// SPDX-License-Identifier: (GPL-2.0+ OR BSD-3-Clause)
/*
 * Xiaomi BE6500 Pro — stock partition（默认分区，rootfs 45 MiB 双槽，分区表来自 SMEM/MIBIB）
 *
 * 硬件来自真机 SSH 实测：IPQ5332/AP-MI01.2 (config@mi01.2)，QCA8386 4x2.5G，
 * QCN9224 PCIe 5G WiFi，512 MiB SPI-NAND，1 GiB RAM。
 * 按键 reset GPIO43 / mesh GPIO16；LED white GPIO37 / orange GPIO39。
 */

/dts-v1/;

#include "ipq5332-common.dtsi"
#include "ipq5332-common-qca8386.dtsi"
#include "ipq5332-common-wifi.dtsi"

#include <dt-bindings/clock/qcom,ipq5332-cmn-pll.h>
#include <dt-bindings/clock/qcom,ipq5332-gcc.h>
#include <dt-bindings/clock/qcom,ipq5332-nsscc.h>

/ {
	model = "Xiaomi BE6500 Pro";
	compatible = "xiaomi,be6500-pro", "qcom,ipq5332";

	aliases {
		led-boot = &led_status_orange;
		led-failsafe = &led_status_orange;
		led-running = &led_status_white;
		led-upgrade = &led_status_white;
	};

	chosen {
		bootargs-append = " root=/dev/ubiblock0_1 cma=0";
	};

	keys {
		compatible = "gpio-keys";
		pinctrl-0 = <&button_pins>;
		pinctrl-names = "default";

		button-mesh {
			label = "mesh";
			gpios = <&tlmm 16 GPIO_ACTIVE_LOW>;
			linux,code = <BTN_9>;
			linux,input-type = <EV_KEY>;
			debounce-interval = <60>;
		};

		button-reset {
			label = "reset";
			gpios = <&tlmm 43 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_RESTART>;
			debounce-interval = <60>;
		};
	};

	leds {
		compatible = "gpio-leds";
		pinctrl-0 = <&led_pins>;
		pinctrl-names = "default";

		led_status_orange: status-orange {
			color = <LED_COLOR_ID_ORANGE>;
			function = LED_FUNCTION_STATUS;
			gpios = <&tlmm 39 GPIO_ACTIVE_HIGH>;
		};

		led_status_white: status-white {
			color = <LED_COLOR_ID_WHITE>;
			function = LED_FUNCTION_STATUS;
			gpios = <&tlmm 37 GPIO_ACTIVE_HIGH>;
		};
	};
};

&ref_48mhz_clk {
	clock-div = <1>;
	clock-mult = <2>;
};

&xo_clk {
	clock-frequency = <24000000>;
};

&mdio {
	status = "okay";
	/* The active vendor Linux DT resets QCA8386 through GPIO45. */
	phy-reset-gpios = <&tlmm 45 GPIO_ACTIVE_LOW>;
};

&qca8386_port1 {
	label = "lan1";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port2 {
	label = "lan2";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port3 {
	label = "lan3";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port4 {
	label = "wan";
	nvmem-cells = <&macaddr_art_0 0>;
	nvmem-cell-names = "mac-address";
};

&qpic_nand {
	status = "okay";

	pinctrl-0 = <&qspi_pins>;
	pinctrl-names = "default";

	flash@0 {
		compatible = "spi-nand";
		reg = <0>;
		#address-cells = <1>;
		#size-cells = <1>;
		nand-ecc-engine = <&qpic_nand>;
		nand-ecc-step-size = <512>;
		nand-bus-width = <8>;

		partitions {
			compatible = "qcom,smem-part";

			partition-0-art {
				label = "0:art";
				read-only;

				nvmem-layout {
					compatible = "fixed-layout";
					#address-cells = <1>;
					#size-cells = <1>;

					macaddr_art_0: mac-address@0 {
						compatible = "mac-base";
						reg = <0x0 0x6>;
						#nvmem-cell-cells = <1>;
					};

					macaddr_art_6: mac-address@6 {
						compatible = "mac-base";
						reg = <0x6 0x6>;
						#nvmem-cell-cells = <1>;
					};

					macaddr_art_c: mac-address@c {
						compatible = "mac-base";
						reg = <0xc 0x6>;
						#nvmem-cell-cells = <1>;
					};
				};
			};
		};
	};
};

&tlmm {
	button_pins: button-pins {
		pins = "gpio16", "gpio43";
		function = "gpio";
		drive-strength = <8>;
		bias-pull-up;
	};

	led_pins: led-pins {
		pins = "gpio37", "gpio39";
		function = "gpio";
		drive-strength = <8>;
		bias-pull-down;
		output-low;
	};
};

&wifi0 {
	qcom,board-id = <18>;
	nvmem-cells = <&macaddr_art_6 0>;
	nvmem-cell-names = "mac-address";
};

&wifi1 {
	qcom,board-id = <2>;
	nvmem-cells = <&macaddr_art_c 0>;
	nvmem-cell-names = "mac-address";
};
DTS_STOCK_EOF

#2) 合并大分区 DTS
cat > target/linux/qualcommbe/dts/ipq5332-be6500-pro-merged.dts <<'DTS_MERGED_EOF'
// SPDX-License-Identifier: (GPL-2.0+ OR BSD-3-Clause)
/*
 * Xiaomi BE6500 Pro — merged partition（合并分区后大分区，rootfs 490.75 MiB 覆盖整片 UBI）
 *
 * 硬件来自真机 SSH 实测：IPQ5332/AP-MI01.2 (config@mi01.2)，QCA8386 4x2.5G，
 * QCN9224 PCIe 5G WiFi，512 MiB SPI-NAND，1 GiB RAM。
 * 按键 reset GPIO43 / mesh GPIO16；LED white GPIO37 / orange GPIO39。
 */

/dts-v1/;

#include "ipq5332-common.dtsi"
#include "ipq5332-common-qca8386.dtsi"
#include "ipq5332-common-wifi.dtsi"

#include <dt-bindings/clock/qcom,ipq5332-cmn-pll.h>
#include <dt-bindings/clock/qcom,ipq5332-gcc.h>
#include <dt-bindings/clock/qcom,ipq5332-nsscc.h>

/ {
	model = "Xiaomi BE6500 Pro";
	compatible = "xiaomi,be6500-pro", "qcom,ipq5332";

	aliases {
		led-boot = &led_status_orange;
		led-failsafe = &led_status_orange;
		led-running = &led_status_white;
		led-upgrade = &led_status_white;
	};

	chosen {
		bootargs-append = " root=/dev/ubiblock0_1 cma=0";
	};

	keys {
		compatible = "gpio-keys";
		pinctrl-0 = <&button_pins>;
		pinctrl-names = "default";

		button-mesh {
			label = "mesh";
			gpios = <&tlmm 16 GPIO_ACTIVE_LOW>;
			linux,code = <BTN_9>;
			linux,input-type = <EV_KEY>;
			debounce-interval = <60>;
		};

		button-reset {
			label = "reset";
			gpios = <&tlmm 43 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_RESTART>;
			debounce-interval = <60>;
		};
	};

	leds {
		compatible = "gpio-leds";
		pinctrl-0 = <&led_pins>;
		pinctrl-names = "default";

		led_status_orange: status-orange {
			color = <LED_COLOR_ID_ORANGE>;
			function = LED_FUNCTION_STATUS;
			gpios = <&tlmm 39 GPIO_ACTIVE_HIGH>;
		};

		led_status_white: status-white {
			color = <LED_COLOR_ID_WHITE>;
			function = LED_FUNCTION_STATUS;
			gpios = <&tlmm 37 GPIO_ACTIVE_HIGH>;
		};
	};
};

&ref_48mhz_clk {
	clock-div = <1>;
	clock-mult = <2>;
};

&xo_clk {
	clock-frequency = <24000000>;
};

&mdio {
	status = "okay";
	/* The active vendor Linux DT resets QCA8386 through GPIO45. */
	phy-reset-gpios = <&tlmm 45 GPIO_ACTIVE_LOW>;
};

&qca8386_port1 {
	label = "lan1";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port2 {
	label = "lan2";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port3 {
	label = "lan3";
	nvmem-cells = <&macaddr_art_0 1>;
	nvmem-cell-names = "mac-address";
};

&qca8386_port4 {
	label = "wan";
	nvmem-cells = <&macaddr_art_0 0>;
	nvmem-cell-names = "mac-address";
};

&qpic_nand {
	status = "okay";

	pinctrl-0 = <&qspi_pins>;
	pinctrl-names = "default";

	flash@0 {
		compatible = "spi-nand";
		reg = <0>;
		#address-cells = <1>;
		#size-cells = <1>;
		nand-ecc-engine = <&qpic_nand>;
		nand-ecc-step-size = <512>;
		nand-bus-width = <8>;

		partitions {
			compatible = "fixed-partitions";
			#address-cells = <1>;
			#size-cells = <1>;

			partition_0_sbl1: partition@0 {
				label = "0:sbl1";
				reg = <0x00000000 0x00180000>;
				read-only;
			};

			partition_0_sbl1_1: partition@180000 {
				label = "0:sbl1_1";
				reg = <0x00180000 0x00180000>;
				read-only;
			};

			partition_0_mibib: partition@300000 {
				label = "0:mibib";
				reg = <0x00300000 0x00100000>;
				read-only;
			};

			partition_0_bootconfig: partition@400000 {
				label = "0:bootconfig";
				reg = <0x00400000 0x00080000>;
				read-only;
			};

			partition_0_bootconfig1: partition@480000 {
				label = "0:bootconfig1";
				reg = <0x00480000 0x00080000>;
				read-only;
			};

			partition_0_qsee: partition@500000 {
				label = "0:qsee";
				reg = <0x00500000 0x00380000>;
				read-only;
			};

			partition_0_qsee_1: partition@880000 {
				label = "0:qsee_1";
				reg = <0x00880000 0x00380000>;
				read-only;
			};

			partition_0_devcfg: partition@c00000 {
				label = "0:devcfg";
				reg = <0x00c00000 0x00080000>;
				read-only;
			};

			partition_0_devcfg_1: partition@c80000 {
				label = "0:devcfg_1";
				reg = <0x00c80000 0x00080000>;
				read-only;
			};

			partition_0_tme: partition@d00000 {
				label = "0:tme";
				reg = <0x00d00000 0x00080000>;
				read-only;
			};

			partition_0_tme_1: partition@d80000 {
				label = "0:tme_1";
				reg = <0x00d80000 0x00080000>;
				read-only;
			};

			partition_0_cdt: partition@e00000 {
				label = "0:cdt";
				reg = <0x00e00000 0x00080000>;
				read-only;
			};

			partition_0_cdt_1: partition@e80000 {
				label = "0:cdt_1";
				reg = <0x00e80000 0x00080000>;
				read-only;
			};

			partition_0_appsblenv: partition@f00000 {
				label = "0:appsblenv";
				reg = <0x00f00000 0x00080000>;
			};

			partition_0_appsbl: partition@f80000 {
				label = "0:appsbl";
				reg = <0x00f80000 0x00180000>;
				read-only;
			};

			partition_0_appsbl_1: partition@1100000 {
				label = "0:appsbl_1";
				reg = <0x01100000 0x00180000>;
				read-only;
			};

			partition_0_art: partition@1280000 {
				label = "0:art";
				reg = <0x01280000 0x00200000>;
				read-only;

				nvmem-layout {
					compatible = "fixed-layout";
					#address-cells = <1>;
					#size-cells = <1>;

					macaddr_art_0: mac-address@0 {
						compatible = "mac-base";
						reg = <0x0 0x6>;
						#nvmem-cell-cells = <1>;
					};

					macaddr_art_6: mac-address@6 {
						compatible = "mac-base";
						reg = <0x6 0x6>;
						#nvmem-cell-cells = <1>;
					};

					macaddr_art_c: mac-address@c {
						compatible = "mac-base";
						reg = <0xc 0x6>;
						#nvmem-cell-cells = <1>;
					};
				};
			};

			partition_0_training: partition@1480000 {
				label = "0:training";
				reg = <0x01480000 0x00080000>;
				read-only;
			};

			partition_0_license: partition@1500000 {
				label = "0:license";
				reg = <0x01500000 0x00040000>;
				read-only;
			};

			/* 合并原厂 rootfs/rootfs_1/overlay/central/docker/app_data/other
			 * 为单一 490.75 MiB rootfs（UBI 覆盖整片可用 NAND）。
			 * 需配合 xiaomi_be6500-pro-merged U-Boot 与大分区 MIBIB 使用。
			 */
			partition_rootfs: partition@1540000 {
				label = "rootfs";
				reg = <0x01540000 0x1eac0000>;
			};
		};
	};
};

&tlmm {
	button_pins: button-pins {
		pins = "gpio16", "gpio43";
		function = "gpio";
		drive-strength = <8>;
		bias-pull-up;
	};

	led_pins: led-pins {
		pins = "gpio37", "gpio39";
		function = "gpio";
		drive-strength = <8>;
		bias-pull-down;
		output-low;
	};
};

&wifi0 {
	qcom,board-id = <18>;
	nvmem-cells = <&macaddr_art_6 0>;
	nvmem-cell-names = "mac-address";
};

&wifi1 {
	qcom,board-id = <2>;
	nvmem-cells = <&macaddr_art_c 0>;
	nvmem-cell-names = "mac-address";
};
DTS_MERGED_EOF

#3) ipq53xx.mk 机型块（文件尾为纯 device define 区，直接 append；幂等）
MK="target/linux/qualcommbe/image/ipq53xx.mk"
if ! grep -q 'define Device/xiaomi_be6500-pro$' "$MK"; then
cat >> "$MK" <<'MK_EOF'

define Device/xiaomi_be6500-pro
	$(call Device/FitImage)
	$(call Device/UbiFit)
	DEVICE_VENDOR := Xiaomi
	DEVICE_MODEL := BE6500 Pro
	DEVICE_DTS_CONFIG := config@mi01.2
	BLOCKSIZE := 128k
	PAGESIZE := 2048
	SOC := ipq5332
	IMAGE_SIZE := 44m
	SUPPORTED_DEVICES += xiaomi,be6500-pro
	DEVICE_PACKAGES := ipq-wifi-xiaomi_be6500
ifneq ($(CONFIG_TARGET_ROOTFS_INITRAMFS),)
	ARTIFACTS := initramfs-factory.ubi
	ARTIFACT/initramfs-factory.ubi := append-image-stage initramfs-uImage.itb | ubinize-kernel
endif
endef
TARGET_DEVICES += xiaomi_be6500-pro
MK_EOF
fi

grep -q 'TARGET_DEVICES += xiaomi_be6500-pro$' "$MK" || { echo "::error::BE6500 Pro 默认分区机型块注入失败"; exit 1; }
echo "== Xiaomi BE6500 Pro: 设备支持注入完成（原厂双槽分区，AX6000 官方式）=="
