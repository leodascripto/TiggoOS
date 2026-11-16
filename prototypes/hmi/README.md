# HMI host prototype (Qt/QML, PySide6)

Runs on a development PC only. All vehicle data is simulated; nothing talks to a car.

![20.5in profile](screenshot-20in.png)

## Run

```sh
sudo apt install libxcb-cursor0                                      # X11 only, required by Qt >= 6.5
python3 -m venv .venv && .venv/bin/pip install PySide6-Essentials   # ~260 MB
.venv/bin/python main.py --profile 10in          # 10.25" head unit (2026 Pro)
.venv/bin/python main.py --profile 20in          # 20.5" cluster + infotainment (2027)
.venv/bin/python main.py --profile 20in --screenshot out.png   # headless: QT_QPA_PLATFORM=offscreen
```

Display resolutions (1920x720 and 3840x720) are ASSUMPTIONS until the real panels are confirmed.
Python is for fast iteration; QML files are reusable from a C++ shell on the target image later.
