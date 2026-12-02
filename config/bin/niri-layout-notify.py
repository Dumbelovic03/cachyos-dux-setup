#!/usr/bin/env python3
import json
import subprocess
import time

labels = {
    0: "ENG · English",
    1: "СРП · Ћирилица",
    2: "SRB · Latinica",
}

while True:
    try:
        proc = subprocess.Popen(
            ["niri", "msg", "--json", "event-stream"],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            bufsize=1,
        )

        layouts = []

        for line in proc.stdout:
            try:
                event = json.loads(line)
            except json.JSONDecodeError:
                continue

            if "KeyboardLayoutsChanged" in event:
                data = event["KeyboardLayoutsChanged"]
                layouts = data.get("keyboard_layouts", {}).get("names", [])

            elif "KeyboardLayoutSwitched" in event:
                idx = event["KeyboardLayoutSwitched"]["idx"]
                label = labels.get(
                    idx,
                    layouts[idx] if idx < len(layouts) else "Nepoznat raspored"
                )

                subprocess.run(
                    ["dms", "notify", "-e", "-t", "1500",
                     "Raspored tastature", label],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                    check=False,
                )

        proc.wait()

    except (OSError, AttributeError):
        pass

    time.sleep(2)
