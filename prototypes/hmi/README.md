# HMI host prototype (Qt/QML, PySide6)

Runs on a development PC only. Vehicle data is simulated, limited to the signals the factory head unit
is known to receive (speed, gear, parking brake, day/night; see research/drivers/vehicle-bus.md).

| Night | Day |
|---|---|
| ![home night](screenshot-home-night.png) | ![home day](screenshot-home-day.png) |

![vehicle signals](screenshot-car.png)
![20.5in profile](screenshot-20in.png)

## Run

```sh
sudo apt install libxcb-cursor0                                      # X11 only, required by Qt >= 6.5
python3 -m venv .venv && .venv/bin/pip install PySide6-Essentials   # ~260 MB
.venv/bin/python main.py                       # 10.25in, 1920x720 (confirmed via Android Auto)
.venv/bin/python main.py --profile 20in        # 20.5in cluster + infotainment (resolution assumed)
.venv/bin/python main.py --screen car --theme night --static
QT_QPA_PLATFORM=offscreen .venv/bin/python main.py --screenshot out.png
```

Keys: 1-6 switch screens, N toggles day/night, R toggles reverse (rear camera overlay).
Simulation: drive cycle P, D (accelerate, cruise, stop), R, P every ~32 s; light sensor flips each cycle.

Design notes: 120 px side dock (same width the factory unit reserves next to Android Auto),
day/night themes, Material Icons paths (Apache-2.0) drawn with QtQuick.Shapes.
