#! /bin/bash
set -e

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

OUTDIR=$PWD/build/busybox 

rm -rf $OUTDIR
mkdir -p $OUTDIR

cd busybox-1.36.1
make O=$OUTDIR defconfig

cd $OUTDIR
sed -i 's/# CONFIG_STATIC is not set/CONFIG_STATIC=y/' .config
sed -i 's/CONFIG_TC=y/CONFIG_TC=n/' .config
sed -i 's/CONFIG_TCPSVD=y/CONFIG_TCPSVD=n/' .config
make -j16
make install

cd _install
mkdir proc sys dev etc etc/init.d

# echo -e "#! /bin/sh \n\
# mount -t proc none /proc \n\
# mount -t sysfs none /sys \n\
# /sbin/mdev -s" > etc/init.d/rcS

echo -e "#! /bin/sh \n\
mount -t proc none /proc \n\
mount -t sysfs none /sys \n\
/sbin/mdev -s \n\
mount -t devtmpfs devtmpfs /dev \n" > etc/init.d/rcS

chmod +x etc/init.d/rcS

mkdir -p ./tools/
cp ../../../tools/* ./tools/

find . | cpio -o --format=newc > ../rootfs.img
cd ../
gzip -c rootfs.img > rootfs.img.gz

# cp rootfs.img ../../prebuilt/arch/aarch64/qemu-aarch64-virt/archive