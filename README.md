# LineageOS 24.0 for the Galaxy Tab A8 Wi-Fi (SM-X200, gta8wifi)

Unofficial build. Not affiliated with LineageOS or Samsung.

The downloads (package, recovery, installer) are on the
[Releases](../../releases) page. This repository holds what is needed to build
the same system from source, apart from the kernel and the device tree, which
have their own repositories.

| Repository | Content |
|---|---|
| [android_kernel_samsung_gta8](https://github.com/NassimDIB/android_kernel_samsung_gta8) | Kernel 6.18 (`android17-6.18` plus the Unisoc and Samsung drivers), GPL-2.0 |
| [android_device_samsung_gta8wifi](https://github.com/NassimDIB/android_device_samsung_gta8wifi) | Device tree |
| [gta8-installer](https://github.com/NassimDIB/gta8-installer) | Guided installer for Windows, macOS and Linux |
| this one | Local manifest, patches, Mesa libraries |

## About this project

Samsung no longer updates this tablet. The aim is a system that stays stable
and lasts, hence the recent kernel (6.18, the current Android common kernel)
rather than the vendor 4.14 one.

**This is vibe-coded.** The port was written with heavy help from an AI coding
assistant, by someone who is not a kernel developer, on a single tablet, with
every change tested on the device. Read the code with that in mind.

**The goal is an official LineageOS build.** It is not there yet. Reviews,
patches, remarks and criticism of the approach are welcome, and so is anyone who
wants to work on it.

## Content

| Folder | Applies to | Base |
|---|---|---|
| `manifest/` | `.repo/local_manifests/` | LineageOS `lineage-24.0` |
| `minigbm/` | `external/minigbm` (`git am`) | `ce79bbee67b3e2ea7abb110e1415e9ceceaa6471` |
| `vendor_lineage/` | `vendor/lineage` (`git apply`), only needed when `OUT_DIR` is a relative path other than `out` | `94f46fd50cb20a0f3b2c9318129e72e1c8377078` |
| `mesa/` | Mesa 25.0.7: one patch and `build-mesa.sh`, which makes the libraries | tag `mesa-25.0.7` |
| `mesa/prebuilt/` | The libraries used in the release, to copy to `vendor/samsung/gta8wifi-mesa` | made by `build-mesa.sh` |

Everything else comes unmodified from LineageOS 24.0.

## Building

```sh
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
mkdir -p .repo/local_manifests
cp gta8wifi-patches/manifest/gta8wifi.xml .repo/local_manifests/
repo sync

# Patches
git -C external/minigbm am "$PWD"/gta8wifi-patches/minigbm/*.patch

# Mesa (Panfrost) libraries, or build them with mesa/build-mesa.sh
mkdir -p vendor/samsung
cp -r gta8wifi-patches/mesa/prebuilt vendor/samsung/gta8wifi-mesa

# Proprietary files, from an extracted Samsung firmware X200XXS6DYG6
cd device/samsung/gta8wifi
./extract-files.py /path/to/the/extracted/firmware
cd ../../..

source build/envsetup.sh
lunch lineage_gta8wifi-cp2a-userdebug
mka bacon
```

The proprietary files are not distributed here. `extract-files.py` was run
from an empty folder against the firmware `X200XXS6DYG6`: the 819 files it
produces are identical to the ones the release was built with.

What was not checked: a build from a freshly synced tree following exactly the
lines above. The release was built in a tree that grew during the port, with
`OUT_DIR=out_rom` (hence the `vendor_lineage` patch) and its own signing keys.

## Never replace `vbmeta`

The package keeps the `vbmeta` of Samsung. On the tablet used for the port, a
replaced `vbmeta` was followed by a black screen that lasted two days.

## Licenses

The patches follow the license of the project they apply to. Mesa is under
the MIT license; its source is <https://gitlab.freedesktop.org/mesa/mesa>, tag
`mesa-25.0.7`, with the patch of `mesa/`.
