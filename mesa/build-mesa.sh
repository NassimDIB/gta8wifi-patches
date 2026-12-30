#!/usr/bin/env bash
# Builds the Mesa libraries of vendor/samsung/gta8wifi-mesa (arm64 and arm).
# Usage: build-mesa.sh <android-ndk-r28c> <empty work directory>
# Needs git, meson, ninja, pkg-config, bison, flex and python3-mako.
set -euo pipefail

[ $# -eq 2 ] || { sed -n '3p' "$0" >&2; exit 2; }
ndk=$(realpath "$1")
here=$(dirname "$(realpath "$0")")
mkdir -p "$2"
cd "$2"
work=$PWD
bin=$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin
[ -x "$bin/llvm-ar" ] || { echo "no NDK in $ndk" >&2; exit 1; }

git clone --depth 1 -b mesa-25.0.7 https://gitlab.freedesktop.org/mesa/mesa.git
git clone --depth 1 -b libdrm-2.4.124 https://gitlab.freedesktop.org/mesa/drm.git libdrm
for p in "$here"/*.patch; do git -C mesa apply "$p"; done

build() { # <lib|lib64> <clang target> <cpu family> <cpu>
  local out=$1 target=$2 family=$3 cpu=$4 stage=$work/stage-$1
  cat > "cross-$out.txt" <<EOF
[binaries]
ar = '$bin/llvm-ar'
c = ['$bin/$target-clang']
cpp = ['$bin/$target-clang++', '-fno-exceptions', '-fno-unwind-tables', '-fno-asynchronous-unwind-tables', '--start-no-unused-arguments', '-static-libstdc++', '--end-no-unused-arguments']
c_ld = 'lld'
cpp_ld = 'lld'
strip = '$bin/llvm-strip'
pkg-config = ['env', 'PKG_CONFIG_LIBDIR=$stage/lib/pkgconfig', 'pkg-config']
[host_machine]
system = 'android'
cpu_family = '$family'
cpu = '$cpu'
endian = 'little'
EOF
  meson setup "drm-$out" libdrm --cross-file "cross-$out.txt" --buildtype release \
    --prefix "$stage" --libdir lib -Ddefault_library=static -Dintel=disabled \
    -Dradeon=disabled -Damdgpu=disabled -Dnouveau=disabled -Dvmwgfx=disabled \
    -Dfreedreno=disabled -Dvc4=disabled -Detnaviv=disabled -Dcairo-tests=disabled \
    -Dman-pages=disabled -Dvalgrind=disabled -Dtests=false -Dudev=false
  ninja -C "drm-$out" install
  meson setup "mesa-$out" mesa --cross-file "cross-$out.txt" --buildtype release \
    --prefix /vendor --libdir "$out" -Dplatforms=android -Dplatform-sdk-version=34 \
    -Dandroid-stub=true -Dandroid-libbacktrace=disabled -Dgallium-drivers=panfrost \
    -Dvulkan-drivers= -Dllvm=disabled -Degl=enabled -Dgles1=enabled -Dgles2=enabled \
    -Dopengl=true -Dgbm=disabled -Dglx=disabled -Dcpp_rtti=false -Dvalgrind=disabled \
    -Dlibunwind=disabled -Dzstd=disabled -Dxmlconfig=disabled \
    --force-fallback-for=expat,zlib
  ninja -C "mesa-$out"
}

build lib64 aarch64-linux-android34 aarch64 armv8
build lib armv7a-linux-androideabi34 arm armv7
echo "Libraries: $work/mesa-lib64 and $work/mesa-lib"
