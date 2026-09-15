#! /bin/bash
set -e

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

OUTDIR=$PWD/build/linux-5.10 

rm -rf $OUTDIR
mkdir -p $OUTDIR

cd linux-5.10

make O=$OUTDIR phytium_cloud_defconfig
make O=$OUTDIR prepare
make O=$OUTDIR modules_prepare

cd $OUTDIR

make -j16 Image modules
