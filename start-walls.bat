<# : batch part, PowerShell skips it
@echo off
rem DreamCon - open the 3 wall screens full screen. Double-click this file.
rem Start the server on the station computer first. Close a screen: click it and press Alt+F4.
rem Settings (station address, page order) are just below, under "settings".
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([IO.File]::ReadAllText('%~f0'))"
pause
exit /b
#>
# DreamCon - wall screens (PowerShell part of this file)
# It finds the monitors itself: every screen except the main one, left to right.

# ---------- settings ----------
$Server = "192.168.1.6"                       # station computer's address (ipconfig there); "localhost" to test on it
$Pages  = @("large", "medium", "small")      # left to right: politics, quality of life, rights
# ------------------------------
# Left to right means the order in Settings > System > Display. If the pages land in the wrong order,
# click Identify there and drag the monitor boxes into the order they physically stand.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -Namespace W -Name U -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
'@
[W.U]::SetProcessDPIAware() | Out-Null   # real pixels for both reading the monitors and moving the windows

$all = [System.Windows.Forms.Screen]::AllScreens
$screens = @($all | Where-Object { -not $_.Primary } | Sort-Object { $_.Bounds.X }, { $_.Bounds.Y })
Write-Host "Monitors (left to right):"; $screens | ForEach-Object { Write-Host "  $($_.DeviceName)  $($_.Bounds)" }
if ($screens.Count -lt $Pages.Count) { Write-Host "Found only $($screens.Count) extra monitor(s), need $($Pages.Count). Turn them all on and try again." }
if ($screens.Count -eq 0) { exit 1 }

$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
            "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
            "$env:LocalAppData\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { Write-Host "Could not find Google Chrome."; exit 1 }

for ($i = 0; $i -lt $Pages.Count -and $i -lt $screens.Count; $i++) {
  $page = $Pages[$i]; $b = $screens[$i].Bounds
  $profile = "$env:LocalAppData\dc-$page"
  if (Test-Path $profile) { Remove-Item $profile -Recurse -Force -ErrorAction SilentlyContinue }   # no remembered window spot
  Start-Process $chrome -ArgumentList @(
    "--app=http://$($Server):8080/$page", "--user-data-dir=`"$profile`"", "--no-first-run",
    "--disable-session-crashed-bubble", "--disable-features=Translate,TranslateUI", "--disable-translate", "--lang=th", "--noerrdialogs")
  # wait for its window (its title is "DreamCon <page>"), then move it onto its monitor, full size
  $win = $null
  for ($t = 0; $t -lt 40 -and -not $win; $t++) {
    Start-Sleep -Milliseconds 500
    $win = Get-Process chrome -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like "DreamCon $page*" } | Select-Object -First 1
  }
  if (-not $win) { Write-Host "$page : window not found (is the server at $Server running?)"; continue }
  # open as a normal window, move it onto its monitor, THEN go full screen there (F11).
  # (moving a window that is already full screen leaves it black on the new monitor)
  $h = $win.MainWindowHandle
  [W.U]::ShowWindow($h, 9) | Out-Null
  [W.U]::SetWindowPos($h, [IntPtr]::Zero, $b.X + 40, $b.Y + 40, $b.Width - 80, $b.Height - 80, 0x0044) | Out-Null
  Start-Sleep -Milliseconds 600
  [W.U]::SetForegroundWindow($h) | Out-Null
  Start-Sleep -Milliseconds 300
  [System.Windows.Forms.SendKeys]::SendWait("{F11}")
  Start-Sleep -Milliseconds 800
  Write-Host "$page -> $($screens[$i].DeviceName)"
}
