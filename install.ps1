# K7 NOTIFIER installer (per-user, no admin needed).
param([switch]$Quiet)   # -Quiet: no console window; progress and result are shown in small message boxes
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ar = (Get-UICulture).Name -like "ar*"
function T($a, $e) { if ($ar) { $a } else { $e } }
$script:form = $null
function Show-Box($text, $icon) {
  Add-Type -AssemblyName System.Windows.Forms
  $opt = if ($ar) { [System.Windows.Forms.MessageBoxOptions]::RtlReading -bor [System.Windows.Forms.MessageBoxOptions]::RightAlign } else { [System.Windows.Forms.MessageBoxOptions]0 }
  [void][System.Windows.Forms.MessageBox]::Show($text, "K7 NOTIFIER", [System.Windows.Forms.MessageBoxButtons]::OK, $icon, [System.Windows.Forms.MessageBoxDefaultButton]::Button1, $opt)
}
function Close-Progress { if ($script:form) { try { $script:form.Close(); $script:form.Dispose() } catch {}; $script:form = $null } }
if ($Quiet) {
  try {
    Add-Type -AssemblyName System.Windows.Forms
    $f = New-Object System.Windows.Forms.Form
    $f.Text = "K7 NOTIFIER"; $f.Width = 380; $f.Height = 120; $f.StartPosition = "CenterScreen"; $f.TopMost = $true
    $f.FormBorderStyle = "FixedDialog"; $f.MaximizeBox = $false; $f.MinimizeBox = $false; $f.ControlBox = $false
    if ($ar) { $f.RightToLeft = "Yes"; $f.RightToLeftLayout = $true }
    $l = New-Object System.Windows.Forms.Label
    $l.Text = (T "جاري تثبيت K7 NOTIFIER… قد يستغرق دقيقة، لا تغلق." "Installing K7 NOTIFIER… this can take a minute, please wait.")
    $l.Dock = "Fill"; $l.TextAlign = "MiddleCenter"
    $f.Controls.Add($l); $f.Show(); [System.Windows.Forms.Application]::DoEvents()
    $script:form = $f
  } catch {}
}
$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:LOCALAPPDATA "Programs\K7 NOTIFIER"
$NODE_VERSION = "v22.16.0"

Write-Host ""
Write-Host "  K7 NOTIFIER"
Write-Host ("  " + (T "جاري التثبيت…" "Installing…"))
Write-Host ""

try {
  # 0) enough free space?
  $free = $null
  try { $free = (New-Object System.IO.DriveInfo ((Get-Item $env:LOCALAPPDATA).PSDrive.Name)).AvailableFreeSpace } catch {}
  if ($null -ne $free -and $free -lt 200MB) { throw (T "المساحة الفاضية على القرص أقل من ٢٠٠ ميجا. فرّغ مساحة وجرّب مرة ثانية." "Less than 200 MB free on the disk. Free some space and try again.") }

  # 1) stop a running copy (politely)
  try { Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:7777/api/quit" -Headers @{ "X-K7" = "1" } -ContentType "application/json" -Body "{}" -TimeoutSec 3 | Out-Null; Start-Sleep -Seconds 2 } catch {}

  # 2) copy files (your data folder and config are never overwritten)
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  $map = @{
    "k7_notifier.js" = "k7_notifier.js"; "dashboard.html" = "dashboard.html"; "k7_tray.ps1" = "k7_tray.ps1";
    "launch.vbs" = "K7 NOTIFIER.vbs"; "k7_background.vbs" = "k7_background.vbs"; "stop_k7.bat" = "stop_k7.bat";
    "PRIVACY.txt" = "PRIVACY.txt"; "k7.ico" = "k7.ico"; "uninstall.ps1" = "uninstall.ps1"; "make_update_manifest.js" = "make_update_manifest.js"
  }
  foreach ($k in $map.Keys) { if (Test-Path (Join-Path $src $k)) { Copy-Item -Force (Join-Path $src $k) (Join-Path $dest $map[$k]) } }
  if (-not (Test-Path (Join-Path $dest "config.json"))) { Copy-Item (Join-Path $src "config.json") (Join-Path $dest "config.json") }
  elseif (Test-Path (Join-Path $src "config.json")) {
    # keep the user's file, but make sure it has the app's Client ID
    $new = Get-Content -Raw (Join-Path $src "config.json") | ConvertFrom-Json
    $cur = Get-Content -Raw (Join-Path $dest "config.json") | ConvertFrom-Json
    if (-not $cur.clientId) { Copy-Item -Force (Join-Path $src "config.json") (Join-Path $dest "config.json") }
  }

  # 3) Node.js: use the one on this PC, or download the official portable copy (checked against nodejs.org's checksums)
  $nodeOk = (Test-Path (Join-Path $dest "runtime\node.exe")) -or (Test-Path "$env:ProgramFiles\nodejs\node.exe") -or [bool](Get-Command node -ErrorAction SilentlyContinue)
  if (-not $nodeOk) {
    Write-Host (T "ينزّل Node.js (مرة وحدة، حوالي ٣٠ ميجا)…" "Downloading Node.js (one time, about 30 MB)…")
    $zipName = "node-$NODE_VERSION-win-x64.zip"
    $tmp = Join-Path $env:TEMP ("k7node_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    $zip = Join-Path $tmp $zipName
    Invoke-WebRequest -UseBasicParsing -Uri "https://nodejs.org/dist/$NODE_VERSION/$zipName" -OutFile $zip
    $sums = (Invoke-WebRequest -UseBasicParsing -Uri "https://nodejs.org/dist/$NODE_VERSION/SHASUMS256.txt").Content
    $want = ($sums -split "`n" | Where-Object { $_ -match [regex]::Escape($zipName) } | Select-Object -First 1).Trim().Split(" ")[0]
    $got = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower()
    if (-not $want -or $want.ToLower() -ne $got) { throw (T "فشل التحقق من ملف Node.js" "Node.js download failed its checksum") }
    # extract only node.exe (Expand-Archive can fail or get blocked by antivirus on the many other files in the zip)
    New-Item -ItemType Directory -Force -Path (Join-Path $dest "runtime") | Out-Null
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $za = [System.IO.Compression.ZipFile]::OpenRead($zip)
    try {
      $entry = $za.Entries | Where-Object { $_.FullName -match '^[^/]+/node\.exe$' } | Select-Object -First 1
      if (-not $entry) { throw (T "ما لقى node.exe داخل الملف" "node.exe was not found in the download") }
      [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $dest "runtime\node.exe"), $true)
    } finally { $za.Dispose() }
    Remove-Item -Recurse -Force $tmp
  }

  # 4) shortcuts
  $ws = New-Object -ComObject WScript.Shell
  foreach ($lnk in @((Join-Path ([Environment]::GetFolderPath("Desktop")) "K7 NOTIFIER.lnk"), (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\K7 NOTIFIER.lnk"))) {
    $s = $ws.CreateShortcut($lnk)
    $s.TargetPath = "$env:WINDIR\System32\wscript.exe"
    $s.Arguments = "`"$dest\K7 NOTIFIER.vbs`""
    $s.WorkingDirectory = $dest
    $s.Description = "K7 NOTIFIER"
    if (Test-Path "$dest\k7.ico") { $s.IconLocation = "$dest\k7.ico,0" } else { $s.IconLocation = "$env:WINDIR\System32\shell32.dll,13" }
    $s.Save()
  }

  # 5) "Apps & features" entry
  $ver = ""
  if ((Get-Content -Raw (Join-Path $dest "k7_notifier.js")) -match 'const VERSION = "([\d.]+)"') { $ver = $Matches[1] }
  $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\K7NOTIFIER"
  New-Item -Force -Path $key | Out-Null
  Set-ItemProperty $key DisplayName "K7 NOTIFIER"
  Set-ItemProperty $key DisplayVersion $ver
  Set-ItemProperty $key InstallLocation $dest
  if (Test-Path "$dest\k7.ico") { Set-ItemProperty $key DisplayIcon "$dest\k7.ico" }
  Set-ItemProperty $key UninstallString "powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$dest\uninstall.ps1`""
  Set-ItemProperty $key NoModify 1 -Type DWord
  Set-ItemProperty $key NoRepair 1 -Type DWord

  Write-Host ""
  Write-Host (T "تم التثبيت. جاري تشغيل البرنامج…" "Installed. Starting the program…")
  if ($Quiet) { Close-Progress; Show-Box (T "تم تثبيت K7 NOTIFIER بنجاح. بيفتح البرنامج الحين، وتلقى الاختصار على سطح المكتب." "K7 NOTIFIER was installed. It will open now, and you will find a shortcut on your desktop.") ([System.Windows.Forms.MessageBoxIcon]::Information) }
  Start-Process "$env:WINDIR\System32\wscript.exe" -ArgumentList "`"$dest\K7 NOTIFIER.vbs`"" -WorkingDirectory $dest
  Start-Sleep -Seconds 2
}
catch {
  Write-Host ""
  Write-Host ((T "فشل التثبيت: " "Install failed: ") + $_.Exception.Message) -ForegroundColor Red
  if ($Quiet) { Close-Progress; Show-Box ((T "فشل التثبيت: " "Install failed: ") + $_.Exception.Message) ([System.Windows.Forms.MessageBoxIcon]::Error) }
  else { Read-Host (T "اضغط Enter للإغلاق" "Press Enter to close") }
  exit 1
}
