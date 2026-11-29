# Setting up the two Windows computers

There are two computers:

| | Machine 1: station (master) | Machine 2: wall screens (client) |
|---|---|---|
| Screens | The Frame 32" (lying flat) | 3 × Uperfect 15.6", portrait |
| Plugged in | RPLIDAR C1 (USB), OBSBOT Meet 2 camera, keyboard | nothing else |
| Runs | `server.py` + Chrome showing `/station` | 3 Chrome windows: `/small`, `/medium`, `/large` |
| Needs this repo | **yes** | no, Chrome only (a copy doesn't hurt) |

The wall screens load their pages from machine 1 over the network, so machine 2 doesn't run any of this code. It only needs Chrome and machine 1's address.

Commands go in **PowerShell**. Where a step says *(admin)*, right-click PowerShell and choose **Run as administrator**.

---

## 0. Network (do this first)

1. Connect both computers to your router, preferably by cable.
2. On the master, run `ipconfig` and note the **IPv4 Address**, e.g. `192.168.1.10`.
3. In the router's settings, reserve that address for the master. This is usually called "DHCP reservation" or "static lease". The address then never changes.

This guide uses `192.168.1.10` below. Swap in your own.

---

## 1. Machine 1: station (master)

### 1.1 Install the software
```powershell
winget install -e --id Python.Python.3.12
winget install -e --id Git.Git
winget install -e --id Google.Chrome
```
Close and reopen PowerShell, then:
```powershell
py -m pip install pyserial
```

### 1.2 Get the project
```powershell
cd $HOME
git clone https://github.com/hellonun/dc-installation.git
cd dc-installation
```
To get updates later, run `git pull` inside that folder.

The repo doesn't carry the Mac's calibrations: `color_cal.json` (camera) isn't in git, and the LiDAR calibration in `lidar_config.json` belongs to the Mac setup. Calibrate both on site (1.8 and 1.9).

### 1.3 Thai keyboard
Settings › Time & language › Language & region › **Add a language** › Thai (ไทย). Switch between English and Thai with **Win + Space**.

### 1.4 Check the LiDAR
Plug the C1 in through its adapter board, then:
```powershell
py lidar.py --list
py lidar.py --info
```
`--list` should show a **CP210x** port such as `COM3`. If no port appears, install the **CP210x Universal Windows Driver** from silabs.com, then unplug the C1 and plug it back in. `--info` should end with `health: Good`.

### 1.5 Let the wall computer connect *(admin)*
```powershell
netsh advfirewall firewall add rule name="DreamCon station 8080" dir=in action=allow protocol=TCP localport=8080
```
The first time `server.py` runs, Windows may ask about Python and networks. Allow **Private networks**.

### 1.6 Never sleep, never cut the USB *(admin)*
```powershell
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change monitor-timeout-ac 0
powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setactive SCHEME_CURRENT
```
The fourth line turns off "USB selective suspend", so Windows never cuts power to the LiDAR.

Also turn these off in Settings:
- **Notifications:** Settings › System › Notifications.
- **Updates during the show:** Settings › Windows Update › **Pause updates**.

### 1.7 Screen
Settings › System › Display: The Frame at **1920 × 1080**, **Scale 100%**. Turn the TV's own picture processing off too (Local Dimming, Contrast Enhancer, Energy Saving), as covered earlier, to avoid the lighter strip during the animation.

### 1.8 Calibrate the LiDAR (once on site, again if the sensor or screen moves)
1. Start the server without the sensor:
   ```powershell
   py server.py --nolidar
   ```
2. In Chrome, open `http://localhost:8080/station?calibrate=1` and press **F11** for full screen on The Frame.
3. In a **second** PowerShell window, in the same folder, run:
   ```powershell
   py lidar.py --calibrate
   ```
   Keep the brick off and touch targets 1–6 in order. It saves the calibration to `lidar_config.json`.
4. Stop the server with **Ctrl+C**.

### 1.9 Calibrate the brick colours (once on site, again if the camera, lights, screen brightness or mat board change)
1. Plug in the OBSBOT Meet 2. Install the **OBSBOT Center** app and lock the camera: exposure manual, white balance manual (e.g. 5000 K), HDR off, auto-framing / tracking off, zoom fixed. Restart the computer once and check the settings stayed.
2. Run `py server.py`, then open the calibration page **with the same Chrome command as 1.10**, swapping the address for `http://localhost:8080/station?colorcal=1`. Chrome keeps camera permission per profile, so calibrating in the station's own profile (`dc-station`) means the station can use the camera too. The `--use-fake-ui-for-media-stream` flag lets it use the camera without asking.
3. Pick the OBSBOT in the list, drag a box over the **upper** part of the brick's side.
4. Reddish brick + **1** (3–5 samples, turning and swapping bricks), orangish + **2**, greenish + **3**.
5. Check the live guess with each colour. It saves to `color_cal.json`.

Full details: README › *Brick colour (camera)*.

### 1.10 Start the station (every day)
**One click:** double-click **`start-station.bat`** in the project folder. It starts `server.py` in its own minimised window ("DreamCon SERVER - keep this window open"), waits until it answers, then opens `/station` full screen. If the server is already running, it just opens the station.

Settings are at the top of the file (right-click › Edit):
- **`FRAME_X`:** The Frame's left edge if it isn't the main display.
- **`SERVER_ARGS`:** e.g. `--nolidar` while the sensor is unplugged.
- **`PYTHON`:** the full path to `python.exe`, only if it isn't found automatically. It checks PATH, then Anaconda and Miniconda.

For staff: right-click the file › **Send to › Desktop (create shortcut)**. To have it start by itself when the computer turns on, press Win+R, type `shell:startup`, and put a shortcut there.

**By hand**, the same thing in two steps:
PowerShell window 1:
```powershell
cd $HOME\dc-installation
py server.py
```
Leave it open. It prints each saved message.

PowerShell window 2 opens Chrome full screen on The Frame:
```powershell
& "C:\Program Files\Google\Chrome\Application\chrome.exe" --kiosk --app=http://localhost:8080/station --user-data-dir="$env:LOCALAPPDATA\dc-station" --use-fake-ui-for-media-stream --no-first-run --disable-session-crashed-bubble --disable-features=Translate --noerrdialogs
```
- **Exit:** Alt+F4 closes the full-screen window.
- **The Frame isn't the main display:** add `--window-position=X,0`, where X is the left edge of The Frame in Display settings (e.g. `1920`).
- **No sensor:** use `py server.py --nolidar` and open `/station?debug=1` instead. F2 toggles the brick and the mouse acts as a finger.

### 1.11 Messages
- **First run:** `data\messages.csv` doesn't exist yet, so the server copies `seed\messages.csv` in: the 266 titles from earlier DreamCon sessions. The walls start full, and visitors' messages are added after them. To start empty instead, delete `seed\messages.csv` before the first run.
- **CSV:** `data\messages.csv` opens in Excel with Thai intact.
- **Backups:** an hourly copy goes into `data\backups\`.
- **Git:** neither file is in git. Copy them off at the end of each day, e.g. to a USB stick.

---

## 2. Machine 2: wall screens (3 screens)

### 2.1 Install Chrome
```powershell
winget install -e --id Google.Chrome
```

### 2.2 Screens
Settings › System › Display:
1. Click **Identify** and note which number is which monitor.
2. For each Uperfect, set **Display orientation: Portrait**, **1080 × 1920**, **Scale 100%**.
3. Drag them side by side in the order they stand, left to right, top edges aligned.
4. Note each one's left edge. With three portrait screens side by side, that's **0**, **1080** and **2160**. If a laptop screen sits on the left, add its width.

Then apply the same power settings as machine 1, section 1.6, without the USB line.

### 2.3 Check the connection
With `server.py` running on machine 1, open this in Chrome:
`http://192.168.1.10:8080/small`
You should see "สิทธิและความเป็นธรรม / Rights and Equality" at the top and the scrolling bricks. If you don't, check machine 1's firewall rule (1.5) and that both computers are on the same router.

### 2.4 Start the 3 screens (every day)
**One click:** copy **`start-walls.bat`** from the repo to machine 2. That one file is all it needs. Right-click › Edit and set:
- **`SERVER`:** machine 1's address, e.g. `192.168.1.10`.
- **`PAGE1`–`PAGE3` and `X1`–`X3`:** which page goes on which monitor, and each monitor's left edge (portrait 1080 wide: 0, 1080, 2160).

Double-click it. It waits until machine 1 answers, so staff can start both computers in any order, then opens the three screens full screen. As on machine 1, put a shortcut on the desktop and, if you like, in `shell:startup`.

**By hand:** one page per table station. Put each on the monitor next to its table:

| Monitor | Page | Shows |
|---|---|---|
| 1 | `/small` | Rights and Equality |
| 2 | `/medium` | Quality of Life |
| 3 | `/large` | Politics and Governance + Constitutional Process |

Change `192.168.1.10` and the `--window-position` values to match yours, and swap the pages between lines if the monitors stand in a different order. Run:
```powershell
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
$flags  = "--kiosk --no-first-run --disable-session-crashed-bubble --disable-features=Translate --noerrdialogs"

Start-Process $chrome "--app=http://192.168.1.10:8080/small  --window-position=0,0    --user-data-dir=`"$env:LOCALAPPDATA\dc-small`" $flags"
Start-Process $chrome "--app=http://192.168.1.10:8080/medium --window-position=1080,0 --user-data-dir=`"$env:LOCALAPPDATA\dc-medium`" $flags"
Start-Process $chrome "--app=http://192.168.1.10:8080/large  --window-position=2160,0 --user-data-dir=`"$env:LOCALAPPDATA\dc-large`" $flags"
```
- **Separate profiles:** each window has its own `--user-data-dir`. That's what lets three full-screen Chrome windows run at once.
- **Exit:** click a screen and press Alt+F4.

**Start machine 1 first** when starting by hand. If machine 2 starts before machine 1 is up, Chrome shows an error page; press **F5** on that screen once machine 1 is running. `start-walls.bat` waits for machine 1 by itself.

---

## Daily checklist
1. Turn on machine 1 and double-click **start-station.bat**.
2. Turn on machine 2 and double-click **start-walls.bat**.
3. Place a brick, pick a topic, type, Send. Check that the message appears on the matching wall screen, in the brick's colour.
4. At the end of the day, copy `data\messages.csv` off machine 1.
5. To shut down: Alt+F4 on each full-screen window, then close the "DreamCon SERVER" window (or press Ctrl+C in it).
