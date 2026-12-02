import { readFileSync, writeFileSync } from "node:fs";

const mainPath = process.argv[2];

if (!mainPath) {
  throw new Error("usage: patch-app.mjs PATH/TO/build/main/main.js");
}

// Upstream ships minified code whose identifiers change between releases.
// Each pattern matches the code's structure and captures the identifiers it
// needs, so a release only breaks a patch when that code really changes.
const id = String.raw`[\w$]+`;
const integration = 'require("./linux-integration.cjs")';
const linux = "process.platform===`linux`";
const patches = [
  {
    name: "stop duplicate Linux instances",
    pattern: String.raw`process\.platform===\`win32\`&&!(${id})&&(${id})\.default\.app\.quit\(\)`,
    replace: (_, lock, electron) => `!${lock}&&${electron}.default.app.quit()`,
  },
  {
    name: "publish runtime state only from the primary instance",
    pattern: String.raw`var (${id})=(${id})\.default\.app\.requestSingleInstanceLock\(\);`,
    replace: (match, lock) => `${match}${integration}.start(${lock});`,
  },
  {
    name: "handle protocol URLs on initial Linux launch",
    pattern: String.raw`process\.platform===\`win32\`&&(${id})\(process\.argv\)`,
    replace: (_, handle) => `${handle}(process.argv)`,
  },
  {
    name: "handle Linux process arguments",
    pattern: String.raw`function (${id})\(e\)\{if\(process\.platform!==\`win32\`\)return;`,
    replace: (_, handle) =>
      `function ${handle}(e){e=${integration}.normalizeProcessArguments(e);`,
  },
  {
    name: "select calendar files instead of the application ASAR",
    pattern: String.raw`let n=e\.slice\(1\)\.find\(e=>(${id})\.default\.existsSync\(e\)\);n&&(${id})\(n\)`,
    replace: (_, fs, isCalendarFile) =>
      `let n=e.slice(1).find(e=>!e.includes(\`://\`)&&${isCalendarFile}(e)&&${fs}.default.existsSync(e));n&&${isCalendarFile}(n)`,
  },
  {
    name: "show the existing window on a second Linux launch",
    pattern: String.raw`\.app\.on\(\`second-instance\`,\(e,t\)=>\{process\.platform===\`win32\`&&\((${id})\(\),(${id})\(t\)\)\}\)`,
    replace: (_, show, handle) =>
      `.app.on(\`second-instance\`,(e,t)=>{t.includes(\`--from-login\`)||(${show}(),${handle}(t))})`,
  },
  {
    name: "keep Linux login launches hidden through renderer readiness",
    pattern: String.raw`(${id})\(\)\.openAsHidden&&(${id})\(\)&&!(${id})\?`,
    replace: (_, settings, openedAtLogin, hidden) =>
      `(${linux}&&process.argv.includes(\`--from-login\`)||${settings}().openAsHidden&&${openedAtLogin}())&&!${hidden}?`,
  },
  {
    name: "use the installed desktop protocol handler",
    pattern: String.raw`(${id})\.default\.app\.setAsDefaultProtocolClient\(`,
    replace: (match) => `${linux}||${match}`,
  },
  {
    name: "report the packaged cron protocol on Linux",
    pattern: String.raw`process\.platform===\`win32\`\?(${id})\(e\):!1:!1\}`,
    replace: (_, check) =>
      `process.platform===\`win32\`?${check}(e):${linux}:!1}`,
  },
  {
    name: "disable the unsupported native Sentry reporter",
    pattern: String.raw`(${id})\|\|(${id})\.init\(\{dsn:`,
    replace: (_, development, sentry) =>
      `${development}||${linux}||${sentry}.init({dsn:`,
  },
  {
    name: "disable package-managed update checks",
    pattern: String.raw`if\((${id})\(\)\)\{(${id})\(\`update-not-available\`\);return\}`,
    replace: (_, disabled, notify) =>
      `if(${linux}||${disabled}()){${notify}(\`update-not-available\`);return}`,
  },
  {
    name: "disable the package-managed update timer",
    pattern: String.raw`=async\(\)=>\{(${id})\.autoUpdater\.autoDownload=!1`,
    replace: (_, updater) =>
      `=async()=>{if(${linux})return;${updater}.autoUpdater.autoDownload=!1`,
  },
  {
    name: "use the current product name",
    pattern: String.raw`title:\`Cron\`,webPreferences:`,
    replace: () => "title:`Notion Calendar`,webPreferences:",
  },
  {
    name: "read Linux autostart state",
    pattern: String.raw`(${id})\.default\.app\.getLoginItemSettings\(`,
    replace: (_, electron) =>
      `${integration}.getLoginItemSettings(${electron}.default.app,`,
  },
  {
    name: "write Linux autostart state",
    pattern: String.raw`(${id})\.default\.app\.setLoginItemSettings\(`,
    replace: (_, electron) =>
      `${integration}.setLoginItemSettings(${electron}.default.app,`,
  },
  {
    name: "publish tray state for Waybar",
    pattern: String.raw`\.ipcMain\.on\(\`cronUpdateTray\`,\(e,t\)=>\{(${id})\(t\)\}\)`,
    replace: (_, update) =>
      `.ipcMain.on(\`cronUpdateTray\`,(e,t)=>{${update}(t),${integration}.updateWaybar(t)})`,
  },
  {
    name: "reset Waybar state when the tray is destroyed",
    pattern: String.raw`\.ipcMain\.on\(\`cronDestroyTray\`,\(\)=>\{(${id})\(\)\}\)`,
    replace: (_, destroy) =>
      `.ipcMain.on(\`cronDestroyTray\`,()=>{${destroy}(),${integration}.updateWaybar()})`,
  },
  {
    name: "bridge Waybar to the native tray interactions",
    pattern: String.raw`(${id})=${id},(${id})=${id},${id}\|\|\1\.on\(\`click\`,\(\)=>\{(${id})\?\.webContents\.send\(\`cronTrayClick\`\)\}\)`,
    replace: (match, _tray, menu, window) =>
      `${match},${integration}.setTrayClicker(()=>${window}?.webContents.send(\`cronTrayClick\`)),${integration}.setMenuOpener(()=>{${menu}&&${window}&&!${window}.isDestroyed()&&${menu}.popup({window:${window}})})`,
  },
];

let source = readFileSync(mainPath, "utf8");

for (const patch of patches) {
  const pattern = new RegExp(patch.pattern, "g");
  const occurrences = source.match(pattern)?.length ?? 0;

  if (occurrences !== 1) {
    throw new Error(
      `${patch.name}: expected one upstream match, found ${occurrences}`,
    );
  }

  source = source.replace(pattern, patch.replace);
}

const bootstrap = `${integration}.install();`;

if (source.includes(bootstrap)) {
  throw new Error("Linux integration bootstrap already exists");
}

writeFileSync(mainPath, `${bootstrap}${source}`);
console.log(`Applied ${patches.length} Notion Calendar Linux patches.`);
