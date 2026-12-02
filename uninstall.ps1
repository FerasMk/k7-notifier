# K7 NOTIFIER uninstaller
$ar = (Get-UICulture).Name -like "ar*"
function T($a, $e) { if ($ar) { $a } else { $e } }
Add-Type -AssemblyName System.Windows.Forms
$dest = Split-Path -Parent $MyInvocation.MyCommand.Path
try { Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:7777/api/quit" -Headers @{ "X-K7" = "1" } -ContentType "application/json" -Body "{}" -TimeoutSec 3 | Out-Null; Start-Sleep -Seconds 2 } catch {}
$ans = [System.Windows.Forms.MessageBox]::Show(
  (T "تبي تحذف بياناتك (القنوات والإعدادات وجلسة تويتش) مع البرنامج؟`nاختر لا لو بتثبّته مرة ثانية وتبي بياناتك ترجع." "Also delete your data (channels, settings, Twitch session)?`nChoose No if you plan to reinstall and want them back."),
  "K7 NOTIFIER", "YesNo", "Question")
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path ([Environment]::GetFolderPath("Desktop")) "K7 NOTIFIER.lnk")
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\K7 NOTIFIER.lnk")
Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\Startup\K7 NOTIFIER.vbs")
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\K7NOTIFIER"
if ($ans -eq "Yes") {
  # we are running from inside the folder, so delete it from a helper after this script ends
  Start-Process cmd.exe -ArgumentList "/c ping -n 3 127.0.0.1 >nul & rd /s /q `"$dest`"" -WindowStyle Hidden
} else {
  foreach ($f in "k7_notifier.js","dashboard.html","k7_tray.ps1","K7 NOTIFIER.vbs","k7_background.vbs","stop_k7.bat","make_update_manifest.js") { Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path $dest $f) }
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $dest "runtime")
}
[System.Windows.Forms.MessageBox]::Show((T "تم حذف البرنامج." "K7 NOTIFIER was removed."), "K7 NOTIFIER") | Out-Null
