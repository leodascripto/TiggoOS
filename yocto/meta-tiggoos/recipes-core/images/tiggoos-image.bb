SUMMARY = "TiggoOS development image: Weston + Qt 6 + TiggoOS HMI (QEMU first)"
LICENSE = "MIT"

require recipes-graphics/images/core-image-weston.bb

IMAGE_INSTALL:append = " \
    qtbase qtbase-plugins qtdeclarative qtdeclarative-qmlplugins qtdeclarative-tools \
    qtwayland qtwayland-plugins qtsvg \
    ttf-bitstream-vera \
    tiggoos-hmi \
"
IMAGE_FEATURES:append = " ssh-server-dropbear"
IMAGE_ROOTFS_EXTRA_SPACE = "524288"
