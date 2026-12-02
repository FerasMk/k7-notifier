// Makes update.json for K7 NOTIFIER updates.
// Usage:  node make_update_manifest.js https://raw.githubusercontent.com/YOU/REPO/main/
// Then upload k7_notifier.js, dashboard.html and update.json to that same place,
// and put  "updateUrl": "<that link>update.json"  in the config.json of the people who should get updates.
const fs = require("fs"), path = require("path"), crypto = require("crypto");
const base = process.argv[2];
if (!base || !/^https:\/\//.test(base)) { console.log("Usage: node make_update_manifest.js https://your-host/path/"); process.exit(1); }
const root = (base.endsWith("/") ? base : base + "/");
const code = fs.readFileSync(path.join(__dirname, "k7_notifier.js"), "utf8");
const version = (/const VERSION = "(\d+\.\d+\.\d+)"/.exec(code) || [])[1];
if (!version) { console.log("Could not read VERSION from k7_notifier.js"); process.exit(1); }
const files = {};
for (const name of ["k7_notifier.js", "dashboard.html"]) {
  const buf = fs.readFileSync(path.join(__dirname, name));
  files[name] = { url: root + name, sha256: crypto.createHash("sha256").update(buf).digest("hex") };
}
fs.writeFileSync(path.join(__dirname, "update.json"), JSON.stringify({ version, notes: process.argv[3] || "", files }, null, 2));
console.log("Wrote update.json for version " + version);
