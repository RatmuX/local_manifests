# Local manifests for rubyx

Redmi Note 12 Pro(+) 5G (MT6877), PixelOS `seventeen-qpr2` (Android 17 QPR2).

```bash
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b seventeen-qpr2 --git-lfs
git clone https://github.com/RatmuX/local_manifests -b seventeen-qpr2-test .repo/local_manifests
repo sync -c --no-clone-bundle --no-tags -j8
.repo/local_manifests/apply-patches.sh

source build/envsetup.sh
lunch custom_rubyx-cp4a-userdebug
m pixelos
```

`apply-patches.sh` applies `patches/` to the PixelOS sources. Every `repo sync` drops the
patches, so run it again after each sync. Do not build if it prints `FAILED`.
