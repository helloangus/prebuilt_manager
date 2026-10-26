#! /bin/bash
set -e

SRCDIR="$(dirname "$(readlink -f "$0")")/rk3588_kernel_release_v1.2.1"
OUTDIR="$PWD/build/rk3588_kernel_release_v1.2.1"

# All generated files go to the external build directory.
rm -rf -- "$OUTDIR"
mkdir -p -- "$OUTDIR"
export RK_OUTDIR="$OUTDIR/output"
export RK_KERNEL_OUTDIR="$OUTDIR/kernel"
export RK_ROCKDEV_DIR="$OUTDIR/rockdev"

cd "$SRCDIR"
./build.sh tl3588_evm_defconfig
./build.sh kernel-make:distclean

# Generate the board's base config and fragments before configuring drivers.
./build.sh kernel-make:olddefconfig
BUILTIN_FEATURES=(
    UIO UIO_PDRV_GENIRQ UIO_PCI_GENERIC
    VIRTIO VIRTIO_MENU VIRTIO_CONSOLE HVC_DRIVER
    VIRTIO_NET NET_FAILOVER FAILOVER VIRTIO_BLK
    VIRTIO_MMIO VIRTIO_MMIO_CMDLINE_DEVICES
    VIRTIO_PCI VIRTIO_PCI_LEGACY
)
CONFIG_ARGS=()
for feature in "${BUILTIN_FEATURES[@]}"; do
    CONFIG_ARGS+=(--enable "$feature")
done
# These in-tree drivers replace the separately supplied rk3588_extra_ko binaries.
# MACVTAP selects TAP; VHOST_NET selects VHOST, which selects VHOST_IOTLB.
MODULE_FEATURES=(TUN MACVLAN MACVTAP TAP VHOST_NET VHOST VHOST_IOTLB)
CONFIG_ARGS+=(--enable MODULES --enable MODULE_UNLOAD --enable VHOST_MENU)
for feature in "${MODULE_FEATURES[@]}"; do
    CONFIG_ARGS+=(--module "$feature")
done
./kernel/scripts/config --file "$RK_KERNEL_OUTDIR/.config" "${CONFIG_ARGS[@]}"
./build.sh kernel-make:olddefconfig

# The SDK's kernel hook normally regenerates the defconfig, discarding the
# settings above. Change only the external SDK config so it preserves them.
sed -i \
    -e 's/^RK_KERNEL_CFG=.*/RK_KERNEL_CFG="olddefconfig"/' \
    -e 's/^RK_KERNEL_CFG_FRAGMENTS=.*/RK_KERNEL_CFG_FRAGMENTS=""/' \
    "$RK_OUTDIR/.config"
./build.sh kernel
