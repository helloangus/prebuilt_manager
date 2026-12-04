#! /bin/bash
set -e

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

OUTDIR=$PWD/build/linux-6.6.32 

rm -rf $OUTDIR
mkdir -p $OUTDIR

cd linux-6.6.32
make O=$OUTDIR defconfig

cd $OUTDIR
../../linux-6.6.32/scripts/config --enable CONFIG_UIO --enable CONFIG_UIO_PDRV_GENIRQ \
 --disable CONFIG_UIO_CIF --disable CONFIG_UIO_DMEM_GENIRQ --disable CONFIG_UIO_AEC --disable CONFIG_UIO_SERCOS3 \
 --disable CONFIG_UIO_PCI_GENERIC --disable CONFIG_UIO_NETX --disable CONFIG_UIO_PRUSS --disable CONFIG_UIO_MF624
# VHOST_NET selects VHOST, which selects VHOST_IOTLB; build all three as modules.
../../linux-6.6.32/scripts/config --enable CONFIG_MODULES --enable CONFIG_VHOST_MENU \
 --module CONFIG_VHOST_NET --module CONFIG_VHOST --module CONFIG_VHOST_IOTLB
make olddefconfig
make -j16

# cp ./arch/arm64/boot/Image ../../prebuilt/arch/aarch64/qemu-aarch64-virt/archive
