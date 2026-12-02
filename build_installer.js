// Builds K7-Setup.exe using IExpress (it comes with Windows). Run it on Windows:  node build_installer.js
// Needs config.public.json next to this file, containing ONLY your public app's clientId (never a clientSecret).
const fs = require("fs"), path = require("path"), cp = require("child_process");
const here = __dirname;
const out = path.join(here, "installer_build"), payload = path.join(out, "payload"), dist = path.join(here, "dist");

let cfg;
try { cfg = JSON.parse(fs.readFileSync(path.join(here, "config.public.json"), "utf8")); }
catch (e) { console.log("Missing config.public.json (it should contain {\"clientId\": \"...\"})."); process.exit(1); }
if (!cfg.clientId || /PUT_|YOUR_/i.test(cfg.clientId)) { console.log("config.public.json has no real clientId yet."); process.exit(1); }
if (cfg.clientSecret) { console.log("config.public.json must NOT contain a clientSecret. Remove it."); process.exit(1); }

fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(payload, { recursive: true });
fs.mkdirSync(dist, { recursive: true });
const files = [["k7_notifier.js"], ["dashboard.html"], ["k7_tray.ps1"], ["K7 NOTIFIER.vbs", "launch.vbs"], ["k7_background.vbs"], ["stop_k7.bat"],
  ["PRIVACY.txt"], ["install.ps1"], ["uninstall.ps1"], ["setup.cmd"], ["make_update_manifest.js"]];
for (const [from, to] of files) fs.copyFileSync(path.join(here, from), path.join(payload, to || from));
fs.writeFileSync(path.join(payload, "config.json"), JSON.stringify({ clientId: cfg.clientId, ...(cfg.updateUrl ? { updateUrl: cfg.updateUrl } : {}) }, null, 2));
const names = fs.readdirSync(payload);

const exe = path.join(dist, "K7-Setup.exe");
const sed = [
  "[Version]", "Class=IEXPRESS", "SEDVersion=3",
  "[Options]", "PackagePurpose=InstallApp", "ShowInstallProgramWindow=0", "HideExtractAnimation=1", "UseLongFileName=1", "InsideCompressed=0",
  "CAB_FixedSize=0", "CAB_ResvCodeSigning=0", "RebootMode=N", "InstallPrompt=", "DisplayLicense=", "FinishMessage=",
  "TargetName=%TargetName%", "FriendlyName=%FriendlyName%", "AppLaunched=%AppLaunched%", "PostInstallCmd=<None>",
  "AdminQuietInstCmd=", "UserQuietInstCmd=", "SourceFiles=SourceFiles",
  "[Strings]", `TargetName=${exe}`, "FriendlyName=K7 NOTIFIER Setup", "AppLaunched=cmd /c setup.cmd",
  ...names.map((n, i) => `FILE${i}="${n}"`),
  "[SourceFiles]", `SourceFiles0=${payload}\\`,
  "[SourceFiles0]", ...names.map((n, i) => `%FILE${i}%=`),
].join("\r\n") + "\r\n";
const sedFile = path.join(out, "k7.sed");
fs.writeFileSync(sedFile, sed);

if (process.platform !== "win32") { console.log("Run this on Windows (IExpress is a Windows tool). The payload folder is ready at: " + payload); process.exit(0); }
console.log("Building K7-Setup.exe …");
const r = cp.spawnSync("iexpress.exe", ["/N", "/Q", sedFile], { stdio: "inherit" });
setTimeout(() => {
  if (fs.existsSync(exe)) console.log("\nDone: " + exe + "\nShare this file. Double-clicking it installs K7 NOTIFIER.");
  else console.log("\nIExpress did not produce the .exe. As a fallback, zip the folder below and tell people to run setup.cmd inside it:\n" + payload);
}, 1500);
