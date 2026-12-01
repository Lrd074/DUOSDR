import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const types = { ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".json": "application/json; charset=utf-8" };
const port = Number(process.env.PORT) || 4173;
const appRoutes = new Set(["/login", "/cadastro", "/recuperar-senha", "/redefinir-senha", "/admin"]);
http.createServer((req, res) => {
  const pathname = decodeURIComponent(new URL(req.url, "http://localhost").pathname);
  if (pathname === "/supabase" || pathname.startsWith("/supabase/")) { res.writeHead(404).end("Not found"); return; }
  const target = path.resolve(root, `.${pathname}`);
  if (target !== root && !target.startsWith(root + path.sep)) { res.writeHead(403).end("Forbidden"); return; }
  const route = pathname.replace(/\/$/, "") || "/";
  const file = target === root || appRoutes.has(route) ? path.join(root, "index.html") : target;
  fs.readFile(file, (error, data) => {
    if (error) { res.writeHead(404).end("Not found"); return; }
    res.writeHead(200, { "Content-Type": types[path.extname(file)] || "application/octet-stream", "Cache-Control": "no-store" });
    res.end(data);
  });
}).listen(port, "127.0.0.1", () => console.log(`SDR na Prática em http://127.0.0.1:${port}`));
