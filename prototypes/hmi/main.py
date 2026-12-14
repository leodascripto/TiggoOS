#!/usr/bin/env python3
"""TiggoOS HMI host prototype (Qt/QML via PySide6).

Runs on a development PC only. No vehicle interaction: all vehicle data is mocked.

Usage:
  .venv/bin/python main.py [--profile 10in|20in] [--scale 0.6] [--screenshot out.png]

Display profiles are ASSUMPTIONS until the real panel resolution is confirmed
(see research/vehicle-hardware/hardware-inventory.md).
"""
import argparse
import sys
from pathlib import Path

from PySide6.QtCore import QTimer, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickWindow  # noqa: F401  registers QQuickWindow type (grabWindow)

PROFILES = {
    # name: (width, height, has_cluster)
    "10in": (1920, 720, False),  # 10.25" head unit, 2026 Pro: 1920x720 @ 240 dpi CONFIRMED via Android Auto
    "20in": (3840, 720, True),   # 20.5" cluster + infotainment, 2027 (resolution UNKNOWN, assumed 2x 1920x720)
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=PROFILES, default="10in")
    ap.add_argument("--scale", type=float, default=0.6, help="window scale on the host screen")
    ap.add_argument("--screenshot", help="render, save PNG and exit")
    ap.add_argument("--screen", default="home",
                    choices=["home", "media", "phone", "maps", "car", "settings"])
    ap.add_argument("--theme", default="auto", choices=["auto", "day", "night"])
    ap.add_argument("--static", action="store_true", help="disable the drive-cycle simulation")
    args = ap.parse_args()

    w, h, cluster = PROFILES[args.profile]
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()
    engine.setInitialProperties({
        "designWidth": w, "designHeight": h, "hasCluster": cluster, "uiScale": args.scale,
        "startScreen": args.screen, "startTheme": args.theme, "simulate": not args.static,
    })
    engine.load(QUrl.fromLocalFile(str(Path(__file__).with_name("Main.qml"))))
    if not engine.rootObjects():
        return 1

    if args.screenshot:
        win = engine.rootObjects()[0]

        def grab():
            try:
                ok = win.grabWindow().save(args.screenshot)
                print(f"screenshot {'saved' if ok else 'FAILED'}: {args.screenshot}")
            finally:
                app.quit()

        QTimer.singleShot(800, grab)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
