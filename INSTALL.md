<!-- BROUILLON, rien n'est publié. Étapes 2 à 6 faites depuis un Samsung DYG6 d'origine le 30 déc. 2026 (ROM 74,
     application 1.0, Odin à la main). Étape 1 (déverrouillage) faite une seule fois, avant cette ROM. -->

# Installing on the SM-X200

**This erases everything on the tablet.** SM-X200 (Wi-Fi) only: do not use it on the SM-X205.

> Steps 2 to 6 have been done from an untouched Samsung system with this build,
> on one tablet. Step 1 (the unlock) was done once, before this build existed.
> The installer (`Tab-A8-Installer`) does the same steps with you.

You need a Windows PC with the Samsung USB driver, Odin 3.14, `adb`
(platform-tools), a reliable cable, and a battery above 60 %.

Files: `lineage-24.0-…-gta8wifi.zip` and `AP_recovery_….tar.md5`. Check their SHA-256.

## 0. Before you start

- The tablet must run the Samsung firmware **X200XXS6DYG6**, the only one this
  build was tested with. A newer bootloader may behave differently.
- Download the complete Samsung firmware for your tablet now. It is your way back.
- Copy your files elsewhere. Remove your Google and Samsung accounts and the
  screen lock, or the factory reset protection may lock you out.

## 1. Unlock the bootloader

This wipes the tablet, trips Knox permanently and voids Samsung features that depend on it.

1. Settings > About tablet > Software information: tap *Build number* seven times.
2. Developer options: enable *OEM unlocking*.
3. Power off. Hold Volume up + Volume down and plug the USB cable into the PC.
4. Long press Volume up, then confirm the unlock.
5. Go through the Samsung setup, connect to Wi-Fi, and check that *OEM unlocking*
   is still enabled (greyed out).

## 2. Flash the recovery

1. Go to Download mode again (step 1.3), then a short press on Volume up.
   With USB debugging enabled, `adb reboot download` does it from the Samsung
   system.
2. In Odin, put `AP_recovery_….tar.md5` in **AP**. In *Options*, untick **Auto Reboot**. Start.
3. **Do not flash any `vbmeta`.** Keep the one of Samsung. On our tablet, a
   replaced `vbmeta` was followed by a black screen that lasted two days.

## 3. Start the recovery

Samsung's system puts its own recovery back if it starts first, so go straight there:
hold Power + Volume down for about seven seconds, until the screen turns black,
then at once move to Power + Volume up and keep holding, with the USB cable
still connected to the PC.

You must see the LineageOS recovery. If you see Samsung's, repeat step 2: it
took us two attempts.

## 4. Erase the data

*Factory reset* > *Format data / factory reset* > *Format data*. This is required:
the data of the Samsung system cannot be read by this one.

## 5. Install

1. *Apply update* > *Apply from ADB*.
2. On the PC: `adb sideload lineage-24.0-…-gta8wifi.zip`. It takes about three minutes.
   The PC may stop at 47 %; what counts is `status 0` on the tablet.

The package writes `boot`, `dtbo` and the system partitions. It does not touch
the bootloader, `vbmeta`, `efs`, `prodnv` or `persist`.

## 6. Google apps (optional)

They are not included. To get them, download `MindTheGapps-17.0.0-arm64-….zip`
from <https://github.com/MindTheGapps/17.0.0-arm64/releases> and install it now,
before the first start:

1. Still in the recovery: *Apply update* > *Apply from ADB*.
2. On the PC: `adb sideload MindTheGapps-17.0.0-arm64-….zip`.
3. The transfer pauses at about 46 % and the recovery shows a red
   *Signature verification failed* error, because the package is not signed by
   this ROM, then asks *Install anyway?* Choose *Yes*.

The installer does these steps by itself, and can download the package for you
("Download the Google apps"). With the Google apps the tablet is slow for 15 to
20 minutes after the first start, while Google updates itself.

## 7. First start

*Reboot system now*. The first start takes two to three minutes.

At that first start the system writes its own copy of the recovery over the one
you flashed. It is the same recovery, signed with the same key.

## Updating

`adb reboot sideload`, then `adb sideload <new zip>`. Data is kept.

## Going back to Samsung

Tested once from this build, with the firmware X200XXS6DYG6.

1. Open the Download mode: from LineageOS, `adb reboot download`, or the buttons of
   step 1.3 followed by a short press on Volume up.
2. In Odin, load the BL, AP and CSC files of the complete Samsung firmware
   (CSC, not HOME_CSC: the data is erased) and press Start. It took about seven
   minutes.
3. The first Samsung start stays on the logo for several minutes.

Do not relock the bootloader.
