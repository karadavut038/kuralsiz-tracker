const { app, BrowserWindow, ipcMain, clipboard, shell } = require("electron");
const path = require("path");

const ALLOWED = ["https://api.henrikdev.xyz/"];

function createWindow() {
  const win = new BrowserWindow({
    width: 1280,
    height: 820,
    minWidth: 380,
    minHeight: 600,
    title: "Kuralsız",
    backgroundColor: "#07090f",
    autoHideMenuBar: true,
    icon: path.join(__dirname, "build", "icon.png"),
    webPreferences: {
      preload: path.join(__dirname, "preload.js"),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  });
  win.setMenuBarVisibility(false);
  win.loadFile(path.join(__dirname, "web", "index.html"));

  // Dış bağlantılar varsayılan tarayıcıda açılsın
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (/^https?:/.test(url)) shell.openExternal(url);
    return { action: "deny" };
  });
}

// Arayüzden gelen API istekleri burada yapılır (tarayıcı kısıtlamasına takılmaz)
ipcMain.handle("http", async (_e, url, headers) => {
  if (!ALLOWED.some((p) => String(url).startsWith(p))) throw new Error("İzin verilmeyen adres");
  const r = await fetch(url, { headers: headers || {} });
  return { status: r.status, body: await r.text() };
});
ipcMain.handle("paste", () => clipboard.readText());

app.whenReady().then(() => {
  createWindow();
  app.on("activate", () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
});
app.on("window-all-closed", () => { if (process.platform !== "darwin") app.quit(); });
