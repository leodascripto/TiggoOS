#!/usr/bin/env bash
# TiggoOS phase-2 image: Yocto Scarthgap (5.0 LTS) + Weston + Qt 6, target qemux86-64 (KVM on the dev PC).
# No sudo. Host packages must already be installed (see docs below).
#
# Usage:
#   scripts/yocto-setup.sh fetch      # clone layers (~1.5 GB) into $YOCTO_ROOT
#   scripts/yocto-setup.sh configure  # create build dir and local.conf / bblayers.conf
#   scripts/yocto-setup.sh build      # bitbake tiggoos image (long: hours on first run)
#   scripts/yocto-setup.sh run        # boot the image in QEMU
#
# Storage: put YOCTO_ROOT on a big disk (>= 120 GB free). Threads are capped by default
# so other workloads on the host keep running.
set -euo pipefail
YOCTO_ROOT=${YOCTO_ROOT:-$HOME/tiggoos-yocto}   # override to a big disk
THREADS=${THREADS:-4}
BRANCH=scarthgap
QT_BRANCH=6.8
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

need_host_tools() {
  local miss=()
  for t in gawk chrpath diffstat lz4c zstd cpio file wget git python3 make gcc; do
    command -v "$t" >/dev/null || miss+=("$t")
  done
  if [ ${#miss[@]} -gt 0 ]; then
    echo "Missing host tools: ${miss[*]}"
    echo "Install (Ubuntu 22.04): sudo apt install gawk chrpath diffstat lz4 texinfo socat python3-pexpect python3-git python3-jinja2 python3-subunit xz-utils debianutils iputils-ping libacl1 unzip"
    exit 1
  fi
}

clone() { # url dir branch
  if [ -d "$2/.git" ]; then git -C "$2" fetch -q --depth 1 origin "$3" && git -C "$2" checkout -q FETCH_HEAD
  else git clone -q --depth 1 -b "$3" "$1" "$2"; fi
  echo "  $2 @ $(git -C "$2" rev-parse --short HEAD)"
}

case "${1:-}" in
fetch)
  mkdir -p "$YOCTO_ROOT/layers"
  cd "$YOCTO_ROOT/layers"
  clone https://git.yoctoproject.org/poky poky "$BRANCH"
  clone https://git.openembedded.org/meta-openembedded meta-openembedded "$BRANCH"
  clone https://code.qt.io/yocto/meta-qt6.git meta-qt6 "$QT_BRANCH"
  du -sh "$YOCTO_ROOT/layers"
  ;;
configure)
  need_host_tools
  cd "$YOCTO_ROOT"
  set +u; source layers/poky/oe-init-build-env build >/dev/null; set -u
  for l in meta-openembedded/meta-oe meta-openembedded/meta-python meta-qt6; do
    bitbake-layers add-layer "$YOCTO_ROOT/layers/$l"
  done
  bitbake-layers add-layer "$REPO_DIR/yocto/meta-tiggoos"
  cat > conf/local.conf <<EOF
MACHINE ?= "qemux86-64"
DISTRO ?= "poky"
DL_DIR ?= "$YOCTO_ROOT/downloads"
SSTATE_DIR ?= "$YOCTO_ROOT/sstate-cache"
BB_NUMBER_THREADS = "$THREADS"
PARALLEL_MAKE = "-j $THREADS"
DISTRO_FEATURES:append = " wayland opengl"
PACKAGECONFIG:append:pn-qemu-system-native = " sdl"
INHERIT += "rm_work"
BB_DISKMON_DIRS = "STOPTASKS,\${TMPDIR},5G,100K STOPTASKS,\${DL_DIR},5G,100K ABORT,\${TMPDIR},1G,10K"
CONF_VERSION = "2"
EOF
  bitbake-layers show-layers
  ;;
build)
  need_host_tools
  cd "$YOCTO_ROOT"
  set +u; source layers/poky/oe-init-build-env build >/dev/null; set -u
  time bitbake tiggoos-image
  ;;
run)
  cd "$YOCTO_ROOT"
  set +u; source layers/poky/oe-init-build-env build >/dev/null; set -u
  runqemu qemux86-64 tiggoos-image kvm gl sdl nographic=0 qemuparams="-m 2048"
  ;;
*)
  sed -n '2,12p' "$0"; exit 1 ;;
esac
