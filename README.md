# Dream Con brick station (browser version)

Setting up the two Windows computers: see **SETUP.md**. The old TouchDesigner test is in `legacy/touchdesigner/` (not used).

| | Machine 1: station | Machine 2: wall screens |
|---|---|---|
| Runs | `server.py` + Chrome showing `/station` on The Frame | 3 Chrome windows: `/small`, `/medium`, `/large` |
| Plugged in | RPLIDAR C1, OBSBOT camera, keyboard | 3 × Uperfect 15.6" (portrait) |

```
RPLIDAR C1 ──USB──┐
OBSBOT camera ────┤ (Chrome)
                  └─> server.py on machine 1 ──> /station  (The Frame)
                        │  saves data/messages.csv
                        └──network──> machine 2: /small  /medium  /large
```

Only one extra package is needed: `pip install pyserial`. Optional: `pip install pyautogui`, so the station window takes the keyboard back if someone clicks on another screen (see *Keyboard focus*). Everything else, fonts included, is in this folder, so it works offline.

## Run it
On the Windows machines, double-click **`start-station.bat`** (machine 1) and **`start-walls.bat`** (machine 2); see SETUP.md. By hand:
```
cd dc-installation
py server.py            (Mac: python3 server.py)
```
Then open **http://localhost:8080/station** in Chrome and make it full screen on The Frame. Stop the server with Ctrl+C.

Without the sensor: `py server.py --nolidar` and open **http://localhost:8080/station?debug=1**
- **F2** puts the brick on and takes it off
- **mouse click** on a topic button = a finger
- the green line at the bottom shows what the page is receiving

## The flow
1. **Invite.** "เสียงของคุณ สร้าง…" is on screen. Put a brick on the spot. The screen goes darker and stays on this page while the camera reads the brick's colour.
2. **Choose a topic.** The whole background takes the brick's colour (the text switches to dark or light to stay readable). One question: "คุณอยากเห็นการเปลี่ยนแปลงอะไรในเรื่อง ___ / What change would you like to see in ___?". The 4 topic buttons wait, all equal, until someone taps one; a tap registers instantly.
3. **Write your message.** The same question stays at the top with the chosen topic. The answer always starts with a fixed "อยากเห็น", the same size as the question, and what they type follows it with no space (up to 80 characters). Enter sends, Esc goes back to the topics. The message is saved as "อยากเห็น…".
4. **Embedding.** The message is drawn into the brick and a soft, brick-shaped glow in the brick's colour spreads across the screen in one smooth curve.
5. **Thank you.** A map of the table (rotated to match how the visitor stands) shows which ring to place the brick on, with an arrow from the brick to the lit circle, and: "ขอบคุณที่ร่วมส่งเสียง / วางอิฐของคุณบนโต๊ะ Dream Constitution ร่วมสร้างการเปลี่ยนแปลงไปด้วยกัน / Thank you for sharing your voice. / Place your brick on the Dream Constitution table and build change together."
6. **Reset.** When the brick is lifted, the screen fades to dark grey, resets, and fades back up to step 1.

If the brick is taken away during steps 2–3, it goes back to the start. If nobody types for 90 s on the message screen, it goes back to the topics.

## Messages
- **CSV:** `data/messages.csv` has time, topic, message and brick colour, and opens in Excel with Thai intact. Each message is written the moment Enter is pressed.
- **Starting messages:** on a new computer, the first run copies `seed/messages.csv` into `data/`: 266 titles from earlier DreamCon sessions, rewritten to start with "อยากเห็น". Gen Z (red) comes from the youth events; orange and green were assigned at random, since those sessions had mixed ages. How they were sorted is in `seed/titles_sorted.csv` (gen and topic guesses) and `seed/messages_with_prefix.csv` (original vs. "อยากเห็น" version, with a "Too different – check" flag on 21 of them). To start empty instead, delete `seed/messages.csv` before the first run (or empty `data/messages.csv` afterwards, keeping the header line).
- **Backups:** an hourly copy goes into `data/backups/`.
- **Server down:** if the station page can't reach the server, the message waits in the browser and is sent when the server is back.

## Wall screens (machine 2)
One page per table station, one per portrait monitor, full screen. Each shows only its station's topics, with the topic as a title in Thai and English:

| Page | Table | Topics |
|---|---|---|
| `http://<machine-1-address>:8080/small` | small circle | Rights and Equality |
| `http://<machine-1-address>:8080/medium` | medium circle | Quality of Life |
| `http://<machine-1-address>:8080/large` | large circle | Politics and Governance + Constitutional Process |

`/wall` still shows every topic, if you ever want an all-in-one screen. A new message appears next on its page with a warm glow. If the network drops, each screen keeps scrolling what it already has; the server's list is always the source of truth once it's back.

Find machine 1's address with `ipconfig` (IPv4 Address). With your router, reserve that address so it never changes.

## Calibration (only if the sensor or the screen moves)
1. Stop `server.py`, then start it again without the sensor: `py server.py --nolidar`.
2. Open `http://localhost:8080/station?calibrate=1` full screen on The Frame.
3. In a second PowerShell window, run `py lidar.py --calibrate`, and touch targets 1–6 in order. Keep the brick and your hands off the screen while it learns the background, then one fingertip per target. The sensor is taken as fixed at the bottom middle of the picture (38 mm below it); only its rotation is measured. If it ever sits elsewhere: `py lidar.py --calibrate --sensor-x 348 --sensor-y -38` (mm from the picture's bottom-left corner).
4. Stop the `--nolidar` server and start `py server.py` normally.

`py lidar.py --raw` shows what the sensor sees.

## Brick colour (camera)
The OBSBOT Meet 2 looks at the side of the brick from table height. When the LiDAR sees a brick, the station waits 0.25 s, averages the camera for 0.7 s while the first page is still up (dark, neutral screen), and matches the colour to the calibration. Then the whole screen turns the brick's colour (the mat board hides the brick itself), and the wall shows the message as a brick in that colour with its generation:

| colour | id | generation |
|---|---|---|
| reddish | `red` | Gen Alpha & Gen Z |
| orangish | `orange` | Gen Y (Millennials) |
| greenish | `green` | Gen X & Boomers |

Names, generations and the on-screen colours are in `web/bricks.json`. If the match isn't sure it tries twice more, then carries on without a colour (dark screen, default brick on the wall).

**Lock the camera first** (OBSBOT Center app): exposure manual, white balance manual (e.g. 5000 K), HDR off, auto-framing / tracking off, zoom fixed. Restart the computer once and check the settings are still there.

**Calibrate** (again whenever the camera, the lights, the screen brightness or the mat board change):
1. Run `py server.py` and open `http://localhost:8080/station?colorcal=1`. Allow the camera (Chrome remembers it for this address).
2. Pick the OBSBOT in the list if it isn't already.
3. Drag a box over the **upper** part of the brick's side; the bottom edge picks up the screen's light.
4. Put a reddish brick down and press **1**. Turn it, swap in another reddish brick, press 1 again: 3–5 samples. Then orange-ish with **2**, greenish with **3**.
5. Put bricks down one at a time and check the live guess. The numbers are distances: smaller is closer, above 32 counts as no match. If two colours are too close, add more samples of both.

It saves to `color_cal.json` next to `server.py`. In `?debug=1`, **F3** cycles through the colours without a camera, and the green line shows the colour and the distances.

## Keyboard focus
Typing only reaches the station if its Chrome window has the keyboard. If someone clicks on another screen, the station page tells `server.py`, which clicks once on the middle of the station window to take the keyboard back (needs `pip install pyautogui`; on a Mac, allow Terminal under System Settings › Privacy & Security › Accessibility; on Windows nothing extra). If the click lands in the wrong place, set `"refocus_xy": [x, y]` in `lidar_config.json`. Turn it off with `py server.py --norefocus`. With `?debug=1`, a yellow note top right shows when the window has lost the keyboard.

Best fix for the show: run only the station window on machine 1 (the wall screens are on machine 2), in Chrome kiosk mode, with no mouse plugged in. The mouse pointer is hidden on the station page anyway, except in `?debug=1` and camera calibration.

## Settings
- **Topics and questions:** `web/topics.json`
- **Sensor, screen size, brick detection:** `lidar_config.json`
- **Brick colours, generations, screen colours:** `web/bricks.json`
- **Screen colour and the darkening:** `BG_BASE` / `DARKEN` near the top of the script in `web/station.html`
- **Which topics each wall page shows:** `STATIONS` near the top of the script in `web/wall.html`
