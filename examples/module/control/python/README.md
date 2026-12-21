# Python Control Examples

These examples show the supported non-graphical Python control API.

Run them from the repository root after building `dawn_control`:

```bash
PYTHONPATH=/home/rschmeitz/dawn/lib python3 examples/module/control/python/simple_gcode_control.py
PYTHONPATH=/home/rschmeitz/dawn/lib python3 examples/module/control/python/crack_stop_control.py
```

`simple_gcode_control.py` sends canonical G-code actions through callbacks.
`crack_stop_control.py` uses `dawn_control.dawn.control` and keeps the stop
decision in Python by reading `outputs["globals"]["cracklength"]`.
