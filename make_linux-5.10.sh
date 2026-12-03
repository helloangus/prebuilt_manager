#! /bin/bash
set -e

export ARCH=arm64
# export CROSS_COMPILE=aarch64-linux-gnu-

export CROSS_COMPILE=/home/angus/dev/tmp/com/gcc-linaro-13.0.0-2022.11-x86_64_aarch64-linux-gnu/bin/aarch64-linux-gnu-

OUTDIR=$PWD/build/linux-5.10 

rm -rf $OUTDIR
mkdir -p $OUTDIR

cd linux-5.10

make O=$OUTDIR phytium_cloud_defconfig

# Apply the functional settings from the root .config. Compiler capabilities
# are detected by Kconfig using the toolchain configured above.
BUILTIN_FEATURES=(
    MODULES MODULE_UNLOAD VHOST_MENU
    # Real-time preemption and debugging.
    EXPERT PREEMPT_RT RCU_BOOST RCU_TRACE
    DEBUG_KERNEL DEBUG_MISC SCHED_DEBUG
    # Networking and Intel Ethernet drivers.
    TUN IPV6 BRIDGE BRIDGE_MRP VLAN_8021Q I40E I40EVF
    # Distributed block storage and SmartPQI.
    BLK_DEV_DRBD DRBD_FAULT_INJECTION BLK_DEV_RBD
    CEPH_LIB_PRETTYDEBUG CEPH_LIB_USE_DNS_RESOLVER SCSI_SMARTPQI
    # IPMI host interfaces and Phytium BMC drivers.
    ACPI_IPMI IPMB_DEVICE_INTERFACE
    IPMI_HANDLER IPMI_DEVICE_INTERFACE IPMI_SI IPMI_SSIF
    IPMI_WATCHDOG IPMI_POWEROFF IPMI_PANIC_EVENT IPMI_PANIC_STRING
    PHYTIUM_KCS_IPMI_BMC PHYTIUM_BT_IPMI_BMC
)
# MACVTAP selects TAP; VHOST_NET selects VHOST, which selects VHOST_IOTLB.
MODULE_FEATURES=(BONDING MACVLAN MACVTAP TAP VHOST_NET VHOST VHOST_IOTLB)
CONFIG_ARGS=(--disable PREEMPT --set-val RCU_BOOST_DELAY 500)
for feature in "${BUILTIN_FEATURES[@]}"; do
    CONFIG_ARGS+=(--enable "$feature")
done
for feature in "${MODULE_FEATURES[@]}"; do
    CONFIG_ARGS+=(--module "$feature")
done
./scripts/config --file "$OUTDIR/.config" "${CONFIG_ARGS[@]}"
make O=$OUTDIR olddefconfig

make O=$OUTDIR prepare
make O=$OUTDIR modules_prepare

cd $OUTDIR

make -j16 Image modules
