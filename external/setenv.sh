#!/bin/bash

function rsync_dir()
{
    if [ ! -d $1 ]; then
        echo "$1 not exist"
        return
    fi
    mkdir -p $PROJECT_OUT/$2
    echo "rsync $1 -> $PROJECT_OUT/$2"; rsync -a --exclude='.git' $1 $PROJECT_OUT/$2 || exit 1
}

###################################
# rsync codes
###################################
mkdir -p $PROJECT_OUT
rsync_dir ./build
rsync_dir ./freertos
rsync_dir ./FreeRTOS-Kernel/ freertos/Source/
rsync_dir ./Lab-Project-FreeRTOS-POSIX/ freertos/Source/FreeRTOS-Plus-POSIX/
rsync_dir ./fsbl
rsync_dir ./opensbi
rsync_dir ./$UBOOT_DIR
rsync_dir ./$LINUX_DIR
rsync_dir ./ramdisk
rsync_dir ./osdrv
rsync_dir ./cvi_mpi
rsync_dir ./oss
rsync_dir ./SensorSupportList/ cvi_mpi/component/isp
rsync_dir ./$BUILDROOT_DIR
rsync_dir ./cnpy
rsync_dir ./cvibuilder
rsync_dir ./cvikernel
rsync_dir ./cvimath
rsync_dir ./cviruntime
rsync_dir ./flatbuffers
rsync_dir ./tdl_sdk
rsync_dir ./cvi_rtsp

###################################
# patch externals
###################################
rsync_dir $EXTERNAL/build .
rsync_dir $EXTERNAL/buildroot/ $BUILDROOT_DIR/
rsync_dir $EXTERNAL/isp_tuning .
rsync_dir $EXTERNAL/ramdisk/ ramdisk/
rsync_dir $EXTERNAL/u-boot/ $UBOOT_DIR/
rsync_dir $EXTERNAL/linux/drivers/fgh100m/ linux_5.10/drivers/net/wireless/fgh100m/

# driver: sg200x is soft link to cv182x
rsync -av $EXTERNAL/SensorSupportList/ $PROJECT_OUT/cvi_mpi/component/isp/

# patch osdrv (vendor kernel drivers, pinned to sophgo/osdrv)
pushd $PROJECT_OUT/osdrv
for patch in "$EXTERNAL/osdrv/patches"/*.patch; do
    # Skip if no patch files match
    [ -f "$patch" ] || continue

    echo "Applying osdrv patch: $(basename "$patch")"
    patch -p1 < "$patch" || {
        echo "Error: Failed to apply $patch"
        exit 1
    }
done
popd

# patch linux kernel
# Apply all patches from the external patches directory
pushd $PROJECT_OUT/$LINUX_DIR
for patch in "$EXTERNAL/linux/patches"/*.patch "$EXTERNAL/linux/patches"/*.diff; do
    # Skip if no patch files match
    [ -f "$patch" ] || continue

    echo "Applying patch: $(basename "$patch")"
    # Apply patch with -p1, reading from stdin
    patch -p1 < "$patch" || {
        echo "Error: Failed to apply $patch"
        exit 1
    }
done
popd

# patch cvi_rtsp (submodule carries local-only commits that cannot be
# pushed upstream; ship fixes as patches here instead)
pushd $PROJECT_OUT/cvi_rtsp
for patch in "$EXTERNAL/cvi_rtsp/patches"/*.patch; do
    # Skip if no patch files match
    [ -f "$patch" ] || continue

    echo "Applying cvi_rtsp patch: $(basename "$patch")"
    patch -p1 < "$patch" || {
        echo "Error: Failed to apply $patch"
        exit 1
    }
done
popd

echo "All patches applied successfully."

# patch buildroot packages
for subdir in $EXTERNAL/buildroot/package/*; do
    if [ -d $subdir ]; then
        pkg_name=$(basename $subdir)
        if [ -f $subdir/Config.in ]; then
            rsync -av --delete $subdir/ $PROJECT_OUT/$BUILDROOT_DIR/package/$pkg_name/
        else
            rsync -av $subdir/ $PROJECT_OUT/$BUILDROOT_DIR/package/$pkg_name/
        fi
    fi
done

ln -sf $TOPDIR/host-tools $PROJECT_OUT/

if [ ! -e "$PROJECT_OUT/cvi_rtsp/.git" ]; then
ln -s ../../../.git/modules/cvi_rtsp/ $PROJECT_OUT/cvi_rtsp/.git
ls -l $PROJECT_OUT/cvi_rtsp/.git
fi

if [ ! -e "$PROJECT_OUT/cvi_mpi/.git" ]; then
ln -s ../../../.git/modules/cvi_mpi/ $PROJECT_OUT/cvi_mpi/.git
ls -l $PROJECT_OUT/cvi_mpi/.git
fi

###################################
# modify build/Makefile
###################################
sed -i 's/${Q}$(MAKE) -C $(BR_DIR).*/${Q}$(MAKE) -C $(BR_DIR) $(BR_DEFCONFIG) BR2_TOOLCHAIN_EXTERNAL_PATH=$(CROSS_COMPILE_PATH) O=$(TARGET_OUTPUT_DIR)/' \
    $PROJECT_OUT/build/Makefile || exit 1
sed -i 's/${Q}$(MAKE) -j${NPROC} -C $(BR_DIR).*/${Q}$(MAKE) -j${NPROC} -C $(BR_DIR) O=$(TARGET_OUTPUT_DIR)/' \
    $PROJECT_OUT/build/Makefile || exit 1

sed -i '/EXTRA_LDFLAGS = $(LIBS).*/aEXTRA_LDFLAGS += -latomic' \
    $PROJECT_OUT/cvi_mpi/sample/venc/Makefile || exit 1

###################################
# modify envsetup_soc.sh
###################################
sed -i 's/^TOP_DIR=$(.*)/TOP_DIR=$PROJECT_OUT/' $PROJECT_OUT/build/envsetup_soc.sh || exit 1
echo "INFO: Change TOP_DIR to \"$PROJECT_OUT in envsetup_soc.sh"\"

sed -i 's/CVI_TARGET_PACKAGES_LIBDIR=.*/CVI_TARGET_PACKAGES_LIBDIR=$(make --no-print-directory print-target-packages-libdir)/' \
    $PROJECT_OUT/build/envsetup_soc.sh || exit 1
sed -i 's/CVI_TARGET_PACKAGES_INCLUDE=.*/CVI_TARGET_PACKAGES_INCLUDE=$(make --no-print-directory print-target-packages-include)/' \
    $PROJECT_OUT/build/envsetup_soc.sh || exit 1
echo "INFO: Fixed CVI_TARGET_PACKAGES_LIBDIR & CVI_TARGET_PACKAGES_INCLUDE in envsetup_soc.sh"\"

# overide build_middleware function
sed -i 's/function build_middleware()/function _build_middleware_()/g' $PROJECT_OUT/build/envsetup_soc.sh || exit 1
sed -i 's/function pack_cfg/function _pack_cfg_/g' $PROJECT_OUT/build/common_functions.sh || exit 1
sed -i 's/function pack_rootfs/function _pack_rootfs_/g' $PROJECT_OUT/build/common_functions.sh || exit 1


# build flatbuffers
sed -i 's/cmake -G Ninja -DCMAKE_INSTALL_PREFIX=$FLATBUFFERS_HOST_PATH/cmake -G Ninja -DFLATBUFFERS_BUILD_TESTS=OFF -DCMAKE_INSTALL_PREFIX=$FLATBUFFERS_HOST_PATH/g' \
    $PROJECT_OUT/cviruntime/build_tpu_sdk.sh || exit 1

# patch cvi_mpi
sed -i '/LOCAL_CFLAGS = $(DEFS) $(INCS)/i LIBS += -ltinyalsa' $PROJECT_OUT/cvi_mpi/modules/isp/cv181x/isp-tool-daemon/isp_daemon_tool/Makefile || exit 1

# override build_cvi_rtsp function
sed -i 's/function build_cvi_rtsp()/function _build_cvi_rtsp_()/g' $PROJECT_OUT/build/envsetup_soc.sh || exit 1
function build_cvi_rtsp()
{(
    cd "$CVI_RTSP_PATH" || return
    BUILD_SERVICE=1 MW_DIR=${MW_PATH} ./build.sh
    BUILD_SERVICE=1 make install DESTDIR="$(pwd)/install" || return "$?"
    make package DESTDIR="$(pwd)/install" || return "$?"
    BUILD_SERVICE=1 make install DESTDIR="${SYSTEM_OUT_DIR}/usr" || return "$?"
)}

# source envsetup_soc.sh
TPU_REL=1
source $PROJECT_OUT/build/envsetup_soc.sh || exit 1

###################################
# overwrite envsetup_soc.sh functions
###################################
function build_middleware()
{(
    print_notice "Run ${FUNCNAME[0]}() overided by $0"

    _build_middleware_ || return $?

    pushd "$MW_PATH"
    cp -fv sample/audio/sample_audio*  ${SYSTEM_OUT_DIR}/usr/bin
    popd

    # ramdisk/rootfs/public/pinmux/musl_riscv64/usr/sbin/cvi_pinmux
    cp -fv ${RAMDISK_PATH}/rootfs/public/pinmux/${SDK_VER}/usr/sbin/cvi_pinmux ${SYSTEM_OUT_DIR}/usr/bin
)}

function pack_cfg
{(
    print_notice "Run ${FUNCNAME[0]}() overided by $0"

    # isp parameter
    cp -v $TOPDIR/isp_tuning/copyBin.sh $ISP_TUNING_PATH
    
    SRC_DIR=${CHIP_ARCH,,}/src
    DST_DIR="$OUTPUT_DIR/rootfs/mnt/cfg/param"

    mkdir -p $DST_DIR

    pushd $ISP_TUNING_PATH
    find "$SRC_DIR" -type f -name "*.bin" -exec cp {} "$DST_DIR" \;
    popd

    mkdir -p $BR_OVERLAY_DIR/mnt
    cp -arf $OUTPUT_DIR/rootfs/mnt/cfg $BR_OVERLAY_DIR/mnt/
)}

function gen_boot_zip()
{
    echo "Run ${FUNCNAME[0]}"

    local targets="fip.bin boot.emmc"

    pushd $OUTPUT_DIR/rawimages
    rm -rfv ../*rawimages.zip
    cp -fv ../fip.bin . || exit 1
    md5sum $targets > md5sum.txt
    zip -j rawimages.zip $targets md5sum.txt || exit 1
    rm -rf fip.bin
    mv -fv rawimages.zip ../${1}.zip
    popd

    echo "${FUNCNAME[0]} ok"
}

function pack_rootfs
{(
    print_notice "Run ${FUNCNAME[0]}() overided by $0"

    gen_boot_zip boot_ota || exit 1
    mkdir -p $SYSTEM_OUT_DIR/resources/
    mv $OUTPUT_DIR/boot_ota.zip $SYSTEM_OUT_DIR/resources/

    _pack_rootfs_ || return $?
)}
