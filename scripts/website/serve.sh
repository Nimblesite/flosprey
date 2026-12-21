#!/usr/bin/env bash
# [FLUTTER-WASM-HOST] Builds target/website (if needed) and serves it locally with application/wasm MIME support.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
out="$repo/target/website"
port=${PORT:-8080}

if [ ! -f "$out/wasm/wonderous.wasm" ] || [ ! -f "$out/wasm/tally-starter.wasm" ] || [ ! -f "$out/wasm/flosprey-bundle.json" ]; then
    bash "$repo/scripts/website/build.sh" "$out"
fi

echo "Serving $out at http://127.0.0.1:$port/ (the Wonderous port runs live at the top of the home page)"
exec node - "$out" "$port" <<'EOF'
const http = require("http");
const fs = require("fs");
const path = require("path");

const root = process.argv[2];
const port = Number(process.argv[3]) || 8080;
const MIME = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".mjs": "application/javascript; charset=utf-8",
  ".wasm": "application/wasm",
  ".ico": "image/vnd.microsoft.icon",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".gif": "image/gif",
  ".ttf": "font/ttf",
  ".json": "application/json",
  ".mp4": "video/mp4",
  ".dart": "text/plain; charset=utf-8",
  ".ts": "text/plain; charset=utf-8",
  ".py": "text/plain; charset=utf-8",
  ".osp": "text/plain; charset=utf-8",
  ".ospml": "text/plain; charset=utf-8",
};

http.createServer((req, res) => {
  const urlPath = decodeURIComponent((req.url || "/").split("?")[0]);
  const rel = urlPath === "/" ? "index.html" : urlPath.replace(/^\/+/, "");
  const fp = path.join(root, rel);
  if (!fp.startsWith(root) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) {
    res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
    res.end("Not found");
    return;
  }
  const ext = path.extname(fp).toLowerCase();
  res.writeHead(200, { "Content-Type": MIME[ext] || "application/octet-stream" });
  fs.createReadStream(fp).pipe(res);
}).listen(port, "127.0.0.1");
EOF
