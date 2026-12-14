SUMMARY = "TiggoOS HMI (QML), same source as prototypes/hmi"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

# Reuse the desktop prototype QML directly from the repository
FILESEXTRAPATHS:prepend := "${THISDIR}/../../../../prototypes/hmi:${THISDIR}/files:"
SRC_URI = "file://Main.qml file://Launcher.qml file://tiggoos-hmi"
S = "${WORKDIR}"

RDEPENDS:${PN} = "qtdeclarative-tools qtdeclarative-qmlplugins qtwayland-plugins"

do_install() {
    install -d ${D}${datadir}/tiggoos-hmi ${D}${bindir}
    install -m 0644 ${WORKDIR}/Main.qml ${WORKDIR}/Launcher.qml ${D}${datadir}/tiggoos-hmi/
    install -m 0755 ${WORKDIR}/tiggoos-hmi ${D}${bindir}/
}
FILES:${PN} = "${datadir}/tiggoos-hmi ${bindir}/tiggoos-hmi"
