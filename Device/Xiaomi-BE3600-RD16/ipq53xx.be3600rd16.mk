
# Xiaomi BE3600 Standard (RD16) - stock dual-slot

define Device/xiaomi_be3600_rd16
	$(call Device/FitImageLzma)
	$(call Device/UbiFit)
	DEVICE_VENDOR := Xiaomi
	DEVICE_MODEL := BE3600 2.5G
	DEVICE_VARIANT := RD16
	DEVICE_NAME := xiaomi_be3600_rd16
	DEVICE_DTS := ipq5332-xiaomi-be3600-rd16
	# 真机 APPSBL board table 含 config@mi04.1-c2，原厂 bootmiwifi 会请求该 DTB
	DEVICE_DTS_CONFIG := config@mi04.1-c2
	SOC := ipq5332
	BLOCKSIZE := 128k
	PAGESIZE := 2048
	# 原厂 UBI kernel 卷 83 LEBs = 10539008 bytes (10292k)
	KERNEL_SIZE := 10292k
	SUPPORTED_DEVICES += xiaomi,rd16
	DEVICE_PACKAGES := kmod-ath12k ath12k-firmware-ipq5332 kmod-qrtr-smd \
		uboot-envtools
endef
TARGET_DEVICES += xiaomi_be3600_rd16

# Xiaomi BE3600 Standard (RD16) - merged large

define Device/xiaomi_be3600_rd16-merged
	$(call Device/FitImageLzma)
	$(call Device/UbiFit)
	DEVICE_VENDOR := Xiaomi
	DEVICE_MODEL := BE3600 2.5G
	DEVICE_VARIANT := RD16 Merged
	DEVICE_NAME := xiaomi_be3600_rd16-merged
	DEVICE_DTS := ipq5332-xiaomi-be3600-rd16-merged
	# 真机 APPSBL board table 含 config@mi04.1-c2，原厂 bootmiwifi 会请求该 DTB
	DEVICE_DTS_CONFIG := config@mi04.1-c2
	SOC := ipq5332
	BLOCKSIZE := 128k
	PAGESIZE := 2048
	# 原厂 UBI kernel 卷 83 LEBs = 10539008 bytes (10292k)
	KERNEL_SIZE := 10292k
	# merged rootfs 0x01040000..0x08000000 (111.75 MiB)
	SUPPORTED_DEVICES += xiaomi,rd16-merged
	DEVICE_PACKAGES := kmod-ath12k ath12k-firmware-ipq5332 kmod-qrtr-smd \
		uboot-envtools
endef
TARGET_DEVICES += xiaomi_be3600_rd16-merged
