# meta-tiggoos

Yocto layer for TiggoOS (Scarthgap 5.0 LTS). Image `tiggoos-image` = core-image-weston + Qt 6.8 + TiggoOS HMI.
First target: `qemux86-64` with KVM. Hardware BSP layers come later, once a board is chosen.

Build: `scripts/yocto-setup.sh fetch|configure|build|run` (see the script header for storage and threads).
In the image: `tiggoos-hmi` starts the HMI on Weston (`--scale=1.0` for a 1920x720 display).
