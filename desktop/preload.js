const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("kuralsiz", {
  http: (url, headers) => ipcRenderer.invoke("http", url, headers),
  paste: () => ipcRenderer.invoke("paste"),
});
