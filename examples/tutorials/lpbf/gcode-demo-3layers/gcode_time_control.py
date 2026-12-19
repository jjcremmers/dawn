#!/usr/bin/env python3
"""Generate ControlModule actions.ndjson from a G-code file.

Computes deltat from feed rates for moves, supports dwell commands (G4),
and allows regex-based deltat overrides from a JSON config.
Each emitted NDJSON record contains exactly one logical G-code command. The
runtime controller drains zero-time records until the next time-advancing
action, so the generator no longer bundles setup commands into later moves.
If travel_resolution is set, each XY move keeps a single G-code line but the
computed deltat is scaled so the travel distance per step is constant.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import sys
from typing import Dict, Iterable, List, Optional, Tuple, Union


class GCodeTimeControl:
    DEFAULT_SKIP_COMMANDS = ["G28", "M149", "M140"]
    ALLOWED_BASEPLATE = {"none", "lock", "release"}

    @staticmethod
    def load_config(path: Optional[str]) -> Dict[str, object]:
        if not path:
            return {}
        with open(path, "r", encoding="utf-8") as handle:
            text = GCodeTimeControl._strip_json_comments(handle.read())
            return json.loads(text)

    @staticmethod
    def _strip_comments(line: str) -> str:
        line = re.sub(r"\([^)]*\)", "", line)
        if ";" in line:
            line = line.split(";", 1)[0]
        return line.strip()

    @staticmethod
    def _strip_json_comments(text: str) -> str:
        out: List[str] = []
        i = 0
        in_string = False
        escape = False
        length = len(text)
        while i < length:
            ch = text[i]
            if in_string:
                out.append(ch)
                if escape:
                    escape = False
                elif ch == "\\":
                    escape = True
                elif ch == "\"":
                    in_string = False
                i += 1
                continue

            if ch == "\"":
                in_string = True
                out.append(ch)
                i += 1
                continue

            if ch == "/" and i + 1 < length:
                nxt = text[i + 1]
                if nxt == "/":
                    i += 2
                    while i < length and text[i] not in "\n\r":
                        i += 1
                    continue
                if nxt == "*":
                    i += 2
                    while i + 1 < length and not (
                        text[i] == "*" and text[i + 1] == "/"
                    ):
                        i += 1
                    i += 2
                    continue

            out.append(ch)
            i += 1

        return "".join(out)

    @staticmethod
    def _parse_words(line: str) -> List[Tuple[str, float]]:
        words: List[Tuple[str, float]] = []
        for token in line.split():
            if len(token) < 2:
                continue
            letter = token[0].upper()
            if not letter.isalpha():
                continue
            value_str = token[1:]
            try:
                value = float(value_str)
            except ValueError:
                continue
            words.append((letter, value))
        return words

    @staticmethod
    def _first_code(words: Iterable[Tuple[str, float]], letter: str) -> Optional[int]:
        for w_letter, value in words:
            if w_letter == letter:
                return int(value)
        return None

    @staticmethod
    def _last_value(words: Iterable[Tuple[str, float]]) -> Dict[str, float]:
        last: Dict[str, float] = {}
        for letter, value in words:
            last[letter] = value
        return last

    @staticmethod
    def _distance(a: Dict[str, float], b: Dict[str, float]) -> float:
        dx = b["X"] - a["X"]
        dy = b["Y"] - a["Y"]
        return math.sqrt(dx * dx + dy * dy)

    @staticmethod
    def _clamp(value: float, min_val: Optional[float], max_val: Optional[float]) -> float:
        if min_val is not None and value < min_val:
            value = min_val
        if max_val is not None and value > max_val:
            value = max_val
        return value

    @staticmethod
    def _get_block(config: Dict[str, object], key: str) -> Dict[str, object]:
        block = config.get(key)
        return block if isinstance(block, dict) else {}

    @staticmethod
    def _apply_overrides(
        line: str, deltat: Optional[float], overrides: List[Dict[str, object]]
    ) -> Tuple[Optional[float], bool, bool]:
        for override in overrides:
            pattern = override.get("match")
            if not isinstance(pattern, str):
                continue
            if re.search(pattern, line):
                if override.get("skip", False):
                    return None, True, True
                if "deltat" in override:
                    try:
                        return float(override["deltat"]), False, True
                    except (TypeError, ValueError):
                        return deltat, False, True
                return deltat, False, True
        return deltat, False, False

    def __init__(self, config: Optional[Union[Dict[str, object], str]] = None) -> None:
        if isinstance(config, str):
            config = self.load_config(config)
        elif config is None:
            config = {}
        elif not isinstance(config, dict):
            raise TypeError("config must be a dict, a config file path, or None")

        start_block = self._get_block(config, "start")
        start_position = start_block.get(
            "position", config.get("start_position", {"X": 0.0, "Y": 0.0, "Z": 0.0})
        )
        self.position = {
            "X": float(start_position.get("X", 0.0)),
            "Y": float(start_position.get("Y", 0.0)),
            "Z": float(start_position.get("Z", 0.0)),
        }

        self.absolute_mode = bool(
            start_block.get("absolute_mode", config.get("absolute_mode", True))
        )
        self.motion_mode: Optional[int] = None

        deltat_block = self._get_block(config, "deltat")
        self.deltat_enabled = True
        default_feed_rate = deltat_block.get(
            "default_feed_rate", config.get("default_feed_rate")
        )
        self.feed_rate = float(default_feed_rate) if default_feed_rate is not None else None
        rapid_feed_rate = deltat_block.get("rapid_feed_rate", config.get("rapid_feed_rate"))
        self.rapid_feed_rate = (
            float(rapid_feed_rate) if rapid_feed_rate is not None else None
        )

        non_move_deltat = deltat_block.get("non_move_deltat", config.get("non_move_deltat"))
        self.non_move_deltat = (
            float(non_move_deltat) if non_move_deltat is not None else None
        )
        fallback_move_deltat = deltat_block.get(
            "fallback_move_deltat", config.get("fallback_move_deltat")
        )
        self.fallback_move_deltat = (
            float(fallback_move_deltat) if fallback_move_deltat is not None else None
        )
        dwell_time = deltat_block.get(
            "dwell_time", deltat_block.get("dwell_default", config.get("dwell_default"))
        )
        self.dwell_time = float(dwell_time) if dwell_time is not None else None
        source_toggle = None
        if "source_toggle" in deltat_block:
            source_toggle = deltat_block.get("source_toggle")
        elif "laser_toggle_deltat" in deltat_block:
            source_toggle = deltat_block.get("laser_toggle_deltat")
        elif "laser_toggle_deltat" in config:
            source_toggle = config.get("laser_toggle_deltat")
        if source_toggle is not None:
            try:
                source_toggle = float(source_toggle)
            except (TypeError, ValueError):
                source_toggle = None
        if source_toggle is not None and source_toggle <= 0.0:
            source_toggle = None
        self.source_toggle = source_toggle

        min_deltat = deltat_block.get("min", config.get("min_deltat", 0.01))
        self.min_deltat = float(min_deltat) if min_deltat is not None else None
        max_deltat = deltat_block.get("max", config.get("max_deltat", 10.0))
        self.max_deltat = float(max_deltat) if max_deltat is not None else None
        travel_resolution = deltat_block.get(
            "travel_resolution", config.get("travel_resolution", 0.2)
        )
        self.travel_resolution = (
            float(travel_resolution) if travel_resolution is not None else None
        )
        if self.travel_resolution is not None and self.travel_resolution <= 0.0:
            self.travel_resolution = None
        steps_per_move = deltat_block.get("steps_per_move", config.get("steps_per_move"))
        try:
            steps_per_move = int(steps_per_move) if steps_per_move is not None else 1
        except (TypeError, ValueError):
            steps_per_move = 1
        if steps_per_move < 1:
            steps_per_move = 1
        self.steps_per_move = steps_per_move
        time_scale = deltat_block.get("scale", config.get("time_scale"))
        self.time_scale = float(time_scale) if time_scale is not None else 1.0

        commands_block = self._get_block(config, "commands")
        overrides = commands_block.get("overrides", config.get("overrides", []))
        if not isinstance(overrides, list):
            overrides = []
        self.overrides = overrides
        skip_list = commands_block.get(
            "skip", config.get("skip", self.DEFAULT_SKIP_COMMANDS)
        )
        if not isinstance(skip_list, list):
            skip_list = list(self.DEFAULT_SKIP_COMMANDS)
        self.skip_set = {str(item).upper() for item in skip_list if isinstance(item, str)}
        if "coalesce_pre_source_on" in commands_block:
            print(
                "gcode_time_control:warn: commands.coalesce_pre_source_on is "
                "deprecated and ignored",
                file=sys.stderr,
            )

        end_block = self._get_block(config, "end")
        self.append_terminate = bool(
            end_block.get("append_terminate", config.get("append_terminate", True))
        )
        end_dwell = end_block.get("end_dwell", config.get("end_dwell", 0.0))
        self.end_dwell = float(end_dwell) if end_dwell is not None else None
        if self.end_dwell is not None and self.end_dwell <= 0.0:
            self.end_dwell = None
        end_baseplate = end_block.get(
            "baseplate", config.get("baseplate", "none")
        )
        if not isinstance(end_baseplate, str):
            raise ValueError("end.baseplate must be a string")
        end_baseplate = end_baseplate.strip().lower()
        if end_baseplate not in self.ALLOWED_BASEPLATE:
            allowed = ", ".join(sorted(self.ALLOWED_BASEPLATE))
            raise ValueError(
                f"Invalid end.baseplate='{end_baseplate}'. "
                f"Allowed values: {allowed}"
            )
        self.end_baseplate = end_baseplate

        self.laser_active = False
        self._actions: List[Dict[str, object]] = []

    @staticmethod
    def _gcode_action(command: str) -> Dict[str, object]:
        return {"type": "gcode", "commands": [command]}

    @property
    def actions(self) -> List[Dict[str, object]]:
        return self._actions

    def process(self, lines: Union[str, Iterable[str]]) -> List[Dict[str, object]]:
        if isinstance(lines, str):
            return self._process_line_core(lines)

        actions: List[Dict[str, object]] = []
        for line in lines:
            actions.extend(self._process_line_core(line))
        return actions

    def finalize(self) -> List[Dict[str, object]]:
        actions: List[Dict[str, object]] = []

        if self.end_dwell is not None:
            dwell_ms = max(1, int(round(self.end_dwell * 1000.0)))
            action: Dict[str, object] = self._gcode_action(f"G4 P{dwell_ms}")
            if self.deltat_enabled:
                action["deltat"] = self.end_dwell
            self._actions.append(action)
            actions.append(action)

        if self.end_baseplate != "none":
            target: Optional[Dict[str, object]] = None
            for action in reversed(self._actions):
                if "deltat" in action:
                    target = action
                    break

            if target is not None:
                target["baseplate"] = self.end_baseplate
            else:
                tiny_dwell = self.source_toggle if self.source_toggle is not None else 0.001
                tiny_dwell = self._clamp(tiny_dwell, self.min_deltat, self.max_deltat)
                tiny_ms = max(1, int(round(tiny_dwell * 1000.0)))
                action = self._gcode_action(f"G4 P{tiny_ms}")
                action["baseplate"] = self.end_baseplate
                if self.deltat_enabled:
                    action["deltat"] = tiny_dwell
                self._actions.append(action)
                actions.append(action)

        if self.append_terminate:
            action = {"terminate": True}
            self._actions.append(action)
            actions.append(action)

        return actions

    @classmethod
    def compute_actions(
        cls,
        gcode_lines: Iterable[str],
        config: Optional[Union[Dict[str, object], str]] = None,
    ) -> List[Dict[str, object]]:
        controller = cls(config)
        controller.process(gcode_lines)
        controller.finalize()
        return controller.actions

    def _process_line_core(self, raw_line: str) -> List[Dict[str, object]]:
        stripped = self._strip_comments(raw_line)
        if not stripped:
            return []

        words = self._parse_words(stripped)
        g_code = self._first_code(words, "G")
        m_code = self._first_code(words, "M")
        values = self._last_value(words)
        has_x = "X" in values
        has_y = "Y" in values
        has_z = "Z" in values
        has_coord = has_x or has_y or has_z
        has_xy = has_x or has_y
        is_move = False
        move_speed: Optional[float] = None
        move_time: Optional[float] = None

        if m_code in (101, 106):
            self.laser_active = True
        elif m_code in (103, 107):
            self.laser_active = False

        if g_code == 90:
            self.absolute_mode = True
        elif g_code == 91:
            self.absolute_mode = False
        elif g_code == 92:
            for axis in ("X", "Y", "Z"):
                if axis in values:
                    self.position[axis] = float(values[axis])

        if g_code in (0, 1):
            self.motion_mode = g_code

        if "F" in values:
            self.feed_rate = float(values["F"])

        deltat: Optional[float] = None
        time_consuming = False

        if g_code == 4:
            if "P" in values:
                deltat = float(values["P"]) / 1000.0
            elif "S" in values:
                deltat = float(values["S"])
            else:
                deltat = self.dwell_time
            time_consuming = True
        elif g_code in (2, 3):
            time_consuming = True
        else:
            is_move = g_code in (0, 1) or (
                g_code is None and self.motion_mode in (0, 1) and has_coord
            )
            if is_move:
                new_pos = dict(self.position)
                for axis in ("X", "Y", "Z"):
                    if axis in values:
                        if self.absolute_mode:
                            new_pos[axis] = float(values[axis])
                        else:
                            new_pos[axis] = self.position[axis] + float(values[axis])

                if has_coord:
                    time_consuming = True
                    eff_feed = self.feed_rate
                    if (
                        (g_code == 0 or (g_code is None and self.motion_mode == 0))
                        and self.rapid_feed_rate is not None
                    ):
                        eff_feed = self.rapid_feed_rate

                    if eff_feed is not None and eff_feed > 0.0:
                        if has_xy:
                            move_dist = self._distance(self.position, new_pos)
                        elif has_z:
                            move_dist = abs(new_pos["Z"] - self.position["Z"])
                        else:
                            move_dist = 0.0
                        if move_dist > 0.0:
                            move_speed = eff_feed / 60.0
                            if move_speed > 0.0:
                                move_time = move_dist / move_speed
                                deltat = move_time

                    if deltat is None:
                        deltat = self.fallback_move_deltat

                self.position = new_pos

        if m_code in (101, 106, 103, 107) and self.source_toggle is not None:
            deltat = self.source_toggle

        if self.skip_set and stripped.split()[0].upper() in self.skip_set:
            return []

        deltat, skip, overridden = self._apply_overrides(
            stripped, deltat, self.overrides
        )
        if skip:
            return []

        if deltat is not None:
            deltat *= self.time_scale

        if (
            self.travel_resolution is not None
            and not overridden
            and is_move
            and has_xy
            and self.laser_active
            and move_speed is not None
            and move_speed > 0.0
            and move_time is not None
        ):
            base_time = move_time * self.time_scale
            if base_time > 0.0:
                resolution_dt = (self.travel_resolution / move_speed) * self.time_scale
                steps = max(1, int(math.ceil(base_time / resolution_dt)))
                deltat = base_time / steps
        elif (
            self.steps_per_move > 1
            and not overridden
            and is_move
            and has_xy
            and deltat is not None
        ):
            deltat = deltat / self.steps_per_move

        if deltat is not None:
            deltat = self._clamp(deltat, self.min_deltat, self.max_deltat)
            if not time_consuming:
                time_consuming = True

        action: Dict[str, object] = self._gcode_action(stripped)
        if time_consuming and deltat is not None and self.deltat_enabled:
            action["deltat"] = deltat

        self._actions.append(action)
        return [action]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Generate actions.ndjson from a G-code file."
    )
    parser.add_argument("--gcode", required=True, help="Path to the input .gcode file.")
    parser.add_argument("--config", help="Path to JSON config for deltat computation.")
    parser.add_argument("--output", required=True, help="Path to write actions.ndjson.")
    args = parser.parse_args()

    try:
        with open(args.gcode, "r", encoding="utf-8") as handle:
            gcode_lines = handle.readlines()
    except OSError as exc:
        print(f"Failed to read G-code file: {exc}", file=sys.stderr)
        return 1

    actions = GCodeTimeControl.compute_actions(gcode_lines, args.config)

    try:
        with open(args.output, "w", encoding="utf-8") as handle:
            for action in actions:
                handle.write(json.dumps(action))
                handle.write("\n")
    except OSError as exc:
        print(f"Failed to write output file: {exc}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
