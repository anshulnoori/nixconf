const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { fileURLToPath } = require("node:url");

let menuOpener;
let trayClicker;

function stateDirectory() {
  if (process.env.XDG_RUNTIME_DIR) {
    return path.join(process.env.XDG_RUNTIME_DIR, "notion-calendar");
  }

  return path.join(os.tmpdir(), `notion-calendar-${process.getuid()}`);
}

function writePrivateFile(name, contents) {
  const directory = stateDirectory();
  const destination = path.join(directory, name);
  const temporary = `${destination}.${process.pid}`;

  fs.mkdirSync(directory, { mode: 0o700, recursive: true });
  fs.chmodSync(directory, 0o700);
  fs.writeFileSync(temporary, contents, { mode: 0o600 });
  fs.renameSync(temporary, destination);
}

function waybarState(state = {}) {
  const title = typeof state.title === "string" ? state.title : "";
  const tooltip = typeof state.tooltip === "string" ? state.tooltip : "";

  return {
    text: title || "󰃭",
    tooltip: tooltip || "Notion Calendar",
    class: title ? "active" : "idle",
    alt: title ? "active" : "idle",
  };
}

function updateWaybar(state) {
  writePrivateFile("waybar.json", `${JSON.stringify(waybarState(state))}\n`);
}

function clearWaybar() {
  writePrivateFile(
    "waybar.json",
    `${JSON.stringify({
      text: "󰃭",
      tooltip: "Notion Calendar is not running",
      class: "offline",
      alt: "offline",
    })}\n`,
  );
}

function autostartPath() {
  const configHome =
    process.env.XDG_CONFIG_HOME || path.join(os.homedir(), ".config");
  return path.join(configHome, "autostart", "com.cron.electron.desktop");
}

function normalizeProcessArguments(arguments) {
  if (process.platform !== "linux") {
    return arguments;
  }

  return arguments.map((argument) => {
    if (!argument.startsWith("file:")) {
      return argument;
    }

    try {
      return fileURLToPath(argument);
    } catch {
      return argument;
    }
  });
}

function getLoginItemSettings(electronApp, options) {
  if (process.platform !== "linux") {
    return electronApp.getLoginItemSettings(options);
  }

  return {
    openAtLogin: fs.existsSync(autostartPath()),
    openAsHidden: false,
    wasOpenedAtLogin: process.argv.includes("--from-login"),
    wasOpenedAsHidden: process.argv.includes("--from-login"),
  };
}

function setLoginItemSettings(electronApp, settings) {
  if (process.platform !== "linux") {
    electronApp.setLoginItemSettings(settings);
    return;
  }

  const destination = autostartPath();

  if (!settings.openAtLogin) {
    fs.rmSync(destination, { force: true });
    return;
  }

  fs.mkdirSync(path.dirname(destination), { mode: 0o700, recursive: true });
  fs.writeFileSync(
    destination,
    [
      "[Desktop Entry]",
      "Type=Application",
      "Name=Notion Calendar",
      "Exec=notion-calendar --from-login",
      "TryExec=notion-calendar",
      "X-GNOME-Autostart-enabled=true",
      "",
    ].join("\n"),
    { mode: 0o600 },
  );
}

function install() {
  if (process.platform !== "linux") {
    return;
  }

  const { app } = require("electron");
  app.setName("Notion Calendar");
  app.setDesktopName("com.cron.electron.desktop");
  process.on("SIGUSR1", () => trayClicker?.());
  process.on("SIGUSR2", () => menuOpener?.());
}

function start(ownsSingleInstanceLock) {
  if (process.platform !== "linux" || !ownsSingleInstanceLock) {
    return;
  }

  writePrivateFile("pid", `${process.pid}\n`);
  updateWaybar();

  process.once("exit", () => {
    fs.rmSync(path.join(stateDirectory(), "pid"), { force: true });
    clearWaybar();
  });
}

function setMenuOpener(opener) {
  menuOpener = opener;
}

function setTrayClicker(clicker) {
  trayClicker = clicker;
}

module.exports = {
  clearWaybar,
  getLoginItemSettings,
  install,
  normalizeProcessArguments,
  setLoginItemSettings,
  setMenuOpener,
  setTrayClicker,
  start,
  updateWaybar,
};
