## 0.2.8 (2026-12-29)

### sg2002_recamera_emmc

- New Features:
    - sscma-node: Home Assistant MQTT discovery component; AprilTag component (ArUco dictionaries)
- Bug Fixes:
    - osdrv: VPSS groups and VENC channels left by a process that died are released when the device node is closed, so the video pipeline can start again after sscma-node restarts (previously needed a reboot)
    - osdrv: an H.264/H.265 channel whose reconstruction buffers cannot be allocated (ION exhausted) stops encoding and returns an error instead of crashing the kernel on the first frame
    - sscma-node: hardened video lifecycle state machine (teardown barriers, retryable PARTIAL state reclaimed at the next entry point, no self-deadlock on the runtime lock); stops on a flag set by the signal handler and tears the pipeline down in the main thread instead of inside the handler
    - sscma-node: release every VPSS/VENC/VI resource on teardown and on a failed start; fix an iterator invalidation in `NodeFactory::clear`
    - sscma-node: fixed 10 fps stream limit and frame-rate control (VPSS hardware frame-rate control restricted to offline mode, online encoder rate decoupled, unbound pump frames gated)
    - Node-RED sscma node no longer reports `Node already exists` after an MQTT reconnect (treats EEXIST on a replayed create as connected)
- Dependencies:
    - sscma-example-sg200x 0.2.6 (sscma-node + supervisor, upstream main incl. PR #44-#51), previously 0.2.5
    - sscma-micro d106483 (sscma-example-sg200x submodule, upstream main incl. PR #104-#107), previously e830d54
    - node-red-contrib-sscma 0.3.8 (upstream npm), previously 0.3.7
- Build:
    - Node-RED module dependencies are pinned by a lockfile (`npm ci`), so builds no longer pick up whatever transitive versions npm resolves that day

## 0.2.7 (2026-12-18)

### sg2002_recamera_emmc

- New Features:
    - Support new-batch SG2002 chips: the FSBL now recognises the Etron DDR3 fitted to the new batch (N20 2Gb KGD in the QFN88 SIP, N25 2Gb discrete); firmware built with the previous FSBL does not start on these chips, so OTA updates to the new batch failed
- Dependencies:
    - fsbl 5a80c12 (sophgo/fsbl weekly rls 2026.11.06), previously 92735b9 (weekly rls 2025.07.15)

## 0.2.6 (2026-10-29)

### sg2002_recamera_emmc

- New Features:
    - Upgrade Node.js to 26.13.0 LTS (V8 14.6): full JIT tiering verified on the C906 core, faster Node-RED responses and lower memory footprint
    - Node.js bundles OpenSSL 3 / libuv 1.52 / small-icu (Unicode property escapes in regex now work, e.g. `/\P{ASCII}/u` used by Node-RED)
- Bug Fixes:
    - socketcan upgraded to 4.3.2 (N-API): the native module no longer segfaults on require under Node.js >= 24, and its ABI now survives future Node.js major upgrades
    - GCC 16 C++ runtime (libstdc++/libgcc_s/libatomic) ships with fence.tso instructions rewritten to full fences (C906 does not implement Ztso)
- Dependencies:
    - Node.js 26.13.0 LTS, cross-built with the riscv-collab GCC 16.1 riscv64-musl toolchain (Node.js >= 24 requires GCC >= 12.2; V8 13.x tier-up is broken on riscv64)
    - socketcan 4.3.2

## 0.2.5 (2026-10-23)

### sg2002_recamera_emmc

- New Features:
    - ONVIF support: the device can be added as an ONVIF camera on NVR/VMS platforms (WS-Discovery + SOAP Device/Media service, stream node ONVIF checkbox and port in Node-RED)
    - Stream node Audio checkbox (RTSP audio track opt-in, default off for NVR compatibility)
- Bug Fixes:
    - ONVIF GetCapabilities response no longer truncated to invalid XML (Hikvision NVRs reported the device offline)
    - RTSP SDP now carries a=fmtp sprop-parameter-sets so strict H264 clients (e.g. Hikvision NVRs) can initialize their decoder
    - nghttp2 package downloads the hashed tar.xz source
- Dependencies:
    - sscma-example-sg200x 0.2.5 (sscma-node + supervisor, upstream)
    - node-red-contrib-sscma 0.3.7 (upstream npm)

## 0.2.4 (2026-03-17)

### sg2002_recamera_emmc

- New Features:
    - Support wifi halow
    - Supports battery voltage detection

## 0.2.3 (2026-01-27)

### sg2002_recamera_emmc

- New Features:
    - Improved `action=train` and `action=model` flows: fetch model info, upload/download models, create cloud app, deploy dashboard, and auto-redirect when ready.
    - Default dashboard flow refactored and re-exported.
    - Enhanced train flow: device type checks, dashboard polling, upload progress, slow upload warning, and cancel option.
    - App list UI: better overflow handling and tooltips for long names.
    - Train API v2: new model info wrappers and types.
    - Improved redirect handling and session management.
    - `sensecraftRequest` now retries on 401 errors.
    - Supports YOLO26 models.

- Bug Fixes:
    - App name overflow no longer hides edit/delete buttons.
    - Upload flow provides progress, warning, and cancel option.
    - Dashboard jump uses current tab with readiness gating.

## 0.2.2 (2026-01-06)

### sg2002_recamera_emmc

- New Features:
    - Add model conversion feature
    - Enable SSH server by default

- Bug Fixes:
    - Disable cdc-acm mode to resolve the issue of being unable to access devices via USB on Linux
    - Solve the problem of incomplete user password input
    - Solve the problem of model upload failure

## 0.2.1 (2025-09-12)

### sg2002_recamera_emmc

- New Features:
    - File browser
    - SSH on/off
    - Optimize network connection
    - Upgrade node-red to 4.1.0
    - Add CDC support
    - Specified node-reddash@1.26.0
    - Increase ION size to 60M
    - Set TPU max to 700MHz

- Bug Fixes:
    - Resolved 'isp err chk:7271(): CSIBDG A fifo overflow'
    - Resolved some other bugs

## 0.2.0 (2025-03-31)

### sg2002_recamera_emmc

- New Features:
    - Add gimbal automatic calibration
    - Add Node-red gimbal flow

- Bug Fixes:
    - Resolved various bugs in the SSCMA

## 0.1.5 (2025-01-22)

### sg2002_recamera_emmc

- New Features:
    - Added support for device discovery
    - Added support for 63-byte WiFi passwords
    - Added support for audio recording
    - Added ability to enable/disable nodes in the SSCMA Node
    - Introduced a more user-friendly interface for improved interaction

- Bug Fixes:
    - Resolved various bugs in the SSCMA Node
    - Resolved various bugs in the SSCMA Supervisor

If you need any more modifications, feel free to ask!
## 0.1.4 (2024-12-23)

### sg2002_recamera_emmc

- New features:
    - support fip and boot partition auto update
    - support /mnt/system/upgrade.sh start *ota.zip
    - support gimbal (spi-can mcp2518fd)
    - add cvi_pinmux tool
    - use udev instead of mdev
    - udev rules for sd auto mount

- Fix bugs:
    - factory reset failed (if sg2002_recamera_emmc_md5sum.txt is not exist)
    - solve the problem that the pc cannot access the Internet when connected via usb
    - dnsmasq fails to run without wifi

## 0.1.3 (2024-11-08)

### sg2002_recamera_emmc

- New features:
    - support 64G emmc

## 0.1.2 (2024-11-01)

### sg2002_recamera_emmc

- New features:
    - support global.gc operation
    - built-in model files

- Fix bugs:
    - solve some supervisor bugs
    - solve some sscma-node bugs

## 0.1.1 (2024-10-30)

### sg2002_recamera_emmc

- New features:
    - limit node-red to version 3.1.14

- Fix bugs:
    - solve some supervisor bugs
    - fix sd_gen_recovery_image.sh script bugs

## 0.1.0 (2024-10-28)

### sg2002_recamera_emmc

- New features:
    - update ov5647 isp params (denoise)
    - optimize ota

## 0.0.9 (2024-10-26)

### sg2002_recamera_emmc

- New features:
    - enable nodejs --v8-lite-mode (disable WebAssembly)
    - optimize system upgrade operations

- Fix bugs:
    - remove node-red-dashboard from node-red
    - solve some sscma-node bug

## 0.0.8 (2024-10-22)

### sg2002_recamera_emmc

- New features:
    - auto swapon /userdata/.swapfile
    - reduce node-red startup time (skip npm -v)
    - supervior
        - add the operation that AP will automatically turn on or off according to the status of WiFi
        - split the wifi scan into two operations: scan wifi and get scan results
        - add a judgement that an upgrade is in progress

- Fix bugs:
    - solve some supervisor bug
    - solve some sscma-node bug

## 0.0.7 (2024-10-16)

### sg2002_recamera_emmc

- New features:
    - reduce ION_SIZE to 50M
    - kernel support swap
    - kernel support advise syscalls
    - update c-ares to 1.32.2
    - update libuv to 1.48.0
    - update nodejs to 22.8.0
    - update node-red to 4.0.0
    - sd supports hotplug
    - close swupdate auto start (`sudo /usr/lib/swupdate/swupdate.sh`)

- Fix bugs:
    - solve some supervisor bug
    - solve some sscma-node bug

## 0.0.6 (2024-10-12)

### sg2002_recamera_emmc

- New features:
    - sensor auto detection (ov5647/sc530ai)
    - supports restore to factory
    - get mac & sn from efuse
    - add sscma-node program
    - supervisor
        - support https service
        - add service status detection
        - add a feature for file management
        - add wifi password verification operation

- Fix bugs:
    - solve some compilation issues
    - solve some supervisor bugs

## 0.0.5 (2024-09-25)

### sg2002_recamera_emmc

- New features:
    - update node-red interface style
    - supervisor
        - add APIs for uploading models and getting model information
        - allow CORS

- Fix bugs:
    - fix the problem that some configuration files did not exist
    - node-red start failed when reset system
    - solve some supervisor bugs

- Docs:
    - add compilation notes

## 0.0.4 (2024-09-12)

### sg2002_recamera_emmc

- New features:
    - buildin supervisor
    - buildin npm@8.11.0 and node-red@v3.1.11
    - update ov5647 isp params
    - supports rootfs overlay (/bin /etc /lib /home /root /usr /var)
    - add recamera as default user
    - supports sudo
    - upgrade icu to 73-2

- Fix bugs:
    - upgrade.sh checksum failed
    - fixed ov5647 mirror

## 0.0.3 (2024-08-30)

### sg2002_recamera_emmc
- update sdk upstream (6cd7a5b)
- support more buildroot packages (mosquitto/avahi/opkg/live555)
- remove reCamera app
- change ota (not compatible with last version) and supports swupdate
- use ncm replace of rndis
- expand rootfs size to 512M, rootfs default readonly (rootfs_rw (on|off))
- auto mount /dev/mmcblk0p6 to /userdata
- update nodejs to 17.9.1

## 0.0.2 (2024-06-24)

### sg2002_recamera_emmc
- update sdk upstream
- support booting from sd (sg2002_reCamera_0.0.2_emmc_sd_compat.zip)
- support sd recovery (sg2002_reCamera_0.0.2_emmc_recovery.zip)

## 0.0.1 (2024-06-21)

### sg2002_recamera_emmc
- First beta release
- SDK: supported emmc/sdcard/leds/wifi/uart/ethernet/ov5647 sensor
- APP: complete basic functions(Overview/Security/Newwork/Terminal/Setting)
