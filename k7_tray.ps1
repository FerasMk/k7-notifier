# K7 NOTIFIER tray icon: shows a small icon next to the clock. Started by the program, closes when the program stops.
param([int]$Port = 7777)
$ErrorActionPreference = "SilentlyContinue"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$created = $false
$mutex = New-Object System.Threading.Mutex($true, "Local\K7NotifierTray", [ref]$created)
if (-not $created) { exit }          # a tray icon is already running

$ar = (Get-UICulture).Name -like "ar*"
$txtOpen = if ($ar) { "فتح اللوحة" } else { "Open dashboard" }
$txtQuit = if ($ar) { "إيقاف K7 NOTIFIER" } else { "Stop K7 NOTIFIER" }
$base = "http://127.0.0.1:$Port"

# icon drawn in code (purple circle with "K7")
$bmp = New-Object System.Drawing.Bitmap 32, 32
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::Transparent)
$g.FillEllipse((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(145, 70, 255))), 0, 0, 31, 31)
$font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$g.DrawString("K7", $font, [System.Drawing.Brushes]::White, 4, 8)
$g.Dispose()
$icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())
try { $icoFile = Join-Path $PSScriptRoot "k7.ico"; if (Test-Path $icoFile) { $icon = New-Object System.Drawing.Icon($icoFile, 32, 32) } } catch {}

function Call-K7($path) {
  try { Invoke-RestMethod -Method Post -Uri "$base$path" -Headers @{ "X-K7" = "1" } -ContentType "application/json" -Body "{}" -TimeoutSec 5 | Out-Null } catch {}
}

$ni = New-Object System.Windows.Forms.NotifyIcon
$ni.Icon = $icon
$ni.Text = "K7 NOTIFIER"
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$mOpen = $menu.Items.Add($txtOpen)
$mQuit = $menu.Items.Add($txtQuit)
$ni.ContextMenuStrip = $menu
$ni.Visible = $true

$mOpen.add_Click({ Call-K7 "/api/open-dashboard" })
$ni.add_DoubleClick({ Call-K7 "/api/open-dashboard" })
$mQuit.add_Click({
  Call-K7 "/api/quit"
  Start-Sleep -Milliseconds 400
  $ni.Visible = $false
  [System.Windows.Forms.Application]::Exit()
})

# leave when the program is gone (3 failed checks in a row)
$script:fails = 0
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 5000
$timer.add_Tick({
  try { Invoke-WebRequest -UseBasicParsing -Uri "$base/" -TimeoutSec 3 | Out-Null; $script:fails = 0 }
  catch { $script:fails++ }
  if ($script:fails -ge 3) { $ni.Visible = $false; [System.Windows.Forms.Application]::Exit() }
})
$timer.Start()

[System.Windows.Forms.Application]::Run()
$ni.Dispose()
$mutex.ReleaseMutex()
