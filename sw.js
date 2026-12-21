/* Service Worker für Döner Clicker: macht die Seite installierbar und offline spielbar.
   index.html wird immer zuerst vom Netz geholt und version.txt nie zwischengespeichert, damit der Update-Hinweis funktioniert. */
const CACHE = "doener-clicker-v2";
const CORE = ["./", "index.html", "manifest.webmanifest", "icon-192.png", "icon-512.png"];
const CDN = ["cdn.jsdelivr.net", "fonts.googleapis.com", "fonts.gstatic.com"];

self.addEventListener("install", e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(CORE)).catch(() => {}).then(() => self.skipWaiting()));
});
self.addEventListener("activate", e => {
  e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});

const keyOf = url => { const u = new URL(url); u.search = ""; u.hash = ""; return u.href; };

async function networkFirst(req) {
  const cache = await caches.open(CACHE);
  try {
    const res = await fetch(req, { cache: "no-store" });
    if (res && res.ok) cache.put(keyOf(req.url), res.clone());
    return res;
  } catch (err) {
    const hit = (await cache.match(keyOf(req.url))) || (await cache.match("index.html")) || (await cache.match("./"));
    if (hit) return hit;
    throw err;
  }
}

async function staleWhileRevalidate(req) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(req);
  const net = fetch(req).then(res => { if (res && (res.ok || res.type === "opaque")) cache.put(req, res.clone()); return res; }).catch(() => hit);
  return hit || net;
}

self.addEventListener("fetch", e => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  if (url.origin === location.origin) {
    if (url.pathname.endsWith("/version.txt")) return; // Update-Prüfung immer direkt übers Netz
    const isPage = req.mode === "navigate" || url.pathname.endsWith("/") || url.pathname.endsWith("index.html");
    e.respondWith(isPage ? networkFirst(req) : staleWhileRevalidate(req));
  } else if (CDN.includes(url.hostname)) {
    e.respondWith(staleWhileRevalidate(req));
  }
  // alles andere (z. B. die Datenbank) läuft direkt über das Netz
});
