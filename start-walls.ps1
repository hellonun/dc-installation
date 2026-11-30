# DreamCon - open the 3 wall screens full screen. Run by start-walls.bat (double-click that).
# It finds the monitors itself: every screen except the main one, left to right.

# ---------- settings ----------
$Server = "192.168.1.6"                       # station computer's address (ipconfig there); "localhost" to test on it
$Pages  = @("large", "medium", "small")      # left to right: politics, quality of life, rights
# ------------------------------

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
# real pixel positions, the same ones Chrome uses, even with display scaling
Add-Type -Namespace W -Name Dpi -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetProcessDPIAware();'
[W.Dpi]::SetProcessDPIAware() | Out-Null

$all = [System.Windows.Forms.Screen]::AllScreens
$screens = @($all | Where-Object { -not $_.Primary } | Sort-Object { $_.Bounds.X })
if ($screens.Count -lt $Pages.Count) {
  Write-Host "Found only $($screens.Count) extra monitor(s), need $($Pages.Count). Turn them all on, then try again."
  Write-Host "Monitors seen:"; $all | ForEach-Object { Write-Host "  $($_.DeviceName)  primary=$($_.Primary)  $($_.Bounds)" }
  if ($screens.Count -eq 0) { Read-Host "Press Enter to close"; exit 1 }
}

$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
            "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
            "$env:LocalAppData\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { Read-Host "Could not find Google Chrome. Press Enter to close"; exit 1 }

for ($i = 0; $i -lt $Pages.Count -and $i -lt $screens.Count; $i++) {
  $page = $Pages[$i]; $b = $screens[$i].Bounds
  $profile = "$env:LocalAppData\dc-$page"
  # start each screen from a clean profile: an old profile remembers its last window spot and ignores the new one
  if (Test-Path $profile) { Remove-Item $profile -Recurse -Force -ErrorAction SilentlyContinue }
  $x = $b.X + 100; $y = $b.Y + 100
  Write-Host "$page -> $($screens[$i].DeviceName) at $x,$y"
  Start-Process $chrome -ArgumentList @(
    "--app=http://$($Server):8080/$page", "--window-position=$x,$y", "--window-size=800,800",
    "--user-data-dir=`"$profile`"", "--kiosk", "--no-first-run", "--disable-session-crashed-bubble",
    "--disable-features=Translate,TranslateUI", "--disable-translate", "--lang=th", "--noerrdialogs")
  Start-Sleep -Seconds 2
}
