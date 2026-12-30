// [FLUTTER-WASM-HOST] Browser Canvas 2D + WASI host for Osprey-compiled Wonderous WebAssembly.
const WASI_EBADF = 8;
const DRAG_SQ = 18 * 18;
const FONTS = [
  ["Yeseva", "assets/fonts/YesevaOne-Regular.ttf", "400"],
  ["Tenor", "assets/fonts/TenorSans-Regular.ttf", "400"],
  ["Raleway", "assets/fonts/Raleway-Regular.ttf", "400"],
  ["Raleway", "assets/fonts/Raleway-Medium.ttf", "500"],
  ["Raleway", "assets/fonts/Raleway-Bold.ttf", "700"],
  ["Cinzel", "assets/fonts/CinzelDecorative-Regular.ttf", "400"],
  ["Cinzel", "assets/fonts/CinzelDecorative-Bold.ttf", "700"],
  ["B612Mono", "assets/fonts/B612Mono-Regular.ttf", "400"],
];
const FONT_STACKS = {
  Yeseva: '"Yeseva", Georgia, serif',
  Tenor: '"Tenor", system-ui, sans-serif',
  Raleway: '"Raleway", system-ui, sans-serif',
  Cinzel: '"Cinzel", Georgia, serif',
  B612Mono: '"B612Mono", ui-monospace, monospace',
};
const SHADOW_LIGHTS = [
  { fall: 0.0, spread: 0.19, sigma: 0.10, alpha: 0.028 },
  { fall: 0.98, spread: -0.18, sigma: 0.645, alpha: 0.246 },
];
const segmenter = typeof Intl !== "undefined" && Intl.Segmenter
  ? new Intl.Segmenter(undefined, { granularity: "grapheme" })
  : null;

const FLAVOR_IDS = { dart: 0, ts: 1, ml: 2, osp: 3, py: 4 };
const FLAVOR_LABELS = ["Dart", "TypeScript", "ML", "Default", "Python"];

function graphemes(text) {
  return segmenter ? [...segmenter.segment(text)].map((s) => s.segment) : [...text];
}

function argbParts(argb) {
  const u = argb >>> 0;
  return [(u >>> 16) & 255, (u >>> 8) & 255, u & 255, ((u >>> 24) & 255) / 255];
}

function argbCss(argb, alphaScale = 1) {
  const [r, g, b, a] = argbParts(argb);
  return `rgba(${r},${g},${b},${(a * alphaScale).toFixed(4)})`;
}

function cssFont(family, weight, size) {
  const stack = FONT_STACKS[family] || FONT_STACKS.Raleway;
  const w = weight > 0 ? weight : 400;
  return `${w} ${size}px ${stack}`;
}

function rrectPath(ctx, x, y, w, h, tl, tr, br, bl) {
  const cap = Math.min(w * 0.5, h * 0.5);
  const r1 = Math.max(0, Math.min(tl, cap));
  const r2 = Math.max(0, Math.min(tr, cap));
  const r3 = Math.max(0, Math.min(br, cap));
  const r4 = Math.max(0, Math.min(bl, cap));
  ctx.beginPath();
  if (typeof ctx.roundRect === "function") {
    ctx.roundRect(x, y, w, h, [r1, r2, r3, r4]);
    return;
  }
  ctx.moveTo(x + r1, y);
  ctx.lineTo(x + w - r2, y);
  ctx.quadraticCurveTo(x + w, y, x + w, y + r2);
  ctx.lineTo(x + w, y + h - r3);
  ctx.quadraticCurveTo(x + w, y + h, x + w - r3, y + h);
  ctx.lineTo(x + r4, y + h);
  ctx.quadraticCurveTo(x, y + h, x, y + h - r4);
  ctx.lineTo(x, y + r1);
  ctx.quadraticCurveTo(x, y, x + r1, y);
  ctx.closePath();
}

function drawIcon(ctx, code, x, y, size, argb) {
  const s = size / 24;
  ctx.save();
  ctx.translate(x, y);
  ctx.scale(s, s);
  ctx.strokeStyle = argbCss(argb);
  ctx.fillStyle = argbCss(argb);
  ctx.lineWidth = 2.1;
  ctx.lineCap = "round";
  ctx.lineJoin = "round";
  ctx.beginPath();
  if (code === 0xe047 || code === 0xe516) {
    ctx.moveTo(5, 12); ctx.lineTo(19, 12);
    if (code === 0xe047) { ctx.moveTo(12, 5); ctx.lineTo(12, 19); }
    ctx.stroke();
  } else if ([0xe15f, 0xe15e, 0xe092, 0xe09b].includes(code)) {
    const arrow = code === 0xe092 || code === 0xe09b;
    const right = code === 0xe15f || code === 0xe09b;
    const tip = 12 + (right ? 1 : -1) * (arrow ? 7 : 3);
    const tail = tip + (right ? -6 : 6);
    if (arrow) {
      ctx.moveTo(24 - tip, 12);
      ctx.lineTo(tip, 12);
    }
    ctx.moveTo(tail, 6);
    ctx.lineTo(tip, 12);
    ctx.lineTo(tail, 18);
    ctx.stroke();
  } else if (code === 0xe16a) {
    ctx.moveTo(6, 6); ctx.lineTo(18, 18);
    ctx.moveTo(18, 6); ctx.lineTo(6, 18); ctx.stroke();
  } else if (code === 0xe159) {
    ctx.arc(12, 12, 9, 0, Math.PI * 2); ctx.stroke();
    ctx.beginPath(); ctx.moveTo(8, 12.2); ctx.lineTo(10.8, 15); ctx.lineTo(16.2, 9.2); ctx.stroke();
  } else if (code === 0xe5fa) {
    for (let i = 0; i < 10; i++) {
      const r = i % 2 === 0 ? 9.5 : 4.2;
      const a = -Math.PI / 2 + (i * Math.PI) / 5;
      if (i === 0) ctx.moveTo(12 + r * Math.cos(a), 12 + r * Math.sin(a));
      else ctx.lineTo(12 + r * Math.cos(a), 12 + r * Math.sin(a));
    }
    ctx.closePath(); ctx.stroke();
  } else if (code === 0xe414) {
    ctx.moveTo(3, 9); ctx.lineTo(12, 3); ctx.lineTo(21, 9); ctx.closePath(); ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(5, 9); ctx.lineTo(5, 19); ctx.moveTo(10, 9); ctx.lineTo(10, 19);
    ctx.moveTo(14, 9); ctx.lineTo(14, 19); ctx.moveTo(19, 9); ctx.lineTo(19, 19);
    ctx.moveTo(3, 19); ctx.lineTo(21, 19); ctx.stroke();
  } else {
    ctx.arc(12, 12, 5, 0, Math.PI * 2); ctx.fill();
  }
  ctx.restore();
}

function fitRect(bw, bh, x, y, w, h, fit, ax, ay) {
  if (fit === 0 || bw <= 0 || bh <= 0) return { sx: 0, sy: 0, sw: bw, sh: bh, dx: x, dy: y, dw: w, dh: h };
  let s = 1;
  if (fit === 1) s = Math.min(w / bw, h / bh);
  else if (fit === 2) s = Math.max(w / bw, h / bh);
  else if (fit === 3) s = w / bw;
  else if (fit === 4) s = h / bh;
  else if (fit === 6) s = bw > w || bh > h ? Math.min(w / bw, h / bh) : 1;
  const dw = Math.min(w, bw * s);
  const dh = Math.min(h, bh * s);
  const sw = dw / s;
  const sh = dh / s;
  return {
    sx: (bw - sw) * (ax + 1) * 0.5, sy: (bh - sh) * (ay + 1) * 0.5, sw, sh,
    dx: x + (w - dw) * (ax + 1) * 0.5, dy: y + (h - dh) * (ay + 1) * 0.5, dw, dh,
  };
}

function tintImage(img, argb, blend) {
  const c = document.createElement("canvas");
  c.width = img.naturalWidth;
  c.height = img.naturalHeight;
  const tctx = c.getContext("2d", { willReadFrequently: true });
  tctx.drawImage(img, 0, 0);
  const data = tctx.getImageData(0, 0, c.width, c.height);
  const px = data.data;
  const u = argb >>> 0;
  const ta = (u >>> 24) & 255;
  const tr = (u >>> 16) & 255;
  const tg = (u >>> 8) & 255;
  const tb = u & 255;
  for (let i = 0; i < px.length; i += 4) {
    const a = px[i + 3];
    if (a === 0) continue;
    const outA = (ta * a + 127) / 255;
    if (blend === 1) {
      px[i] = (px[i] * tr + 127) / 255;
      px[i + 1] = (px[i + 1] * tg + 127) / 255;
      px[i + 2] = (px[i + 2] * tb + 127) / 255;
    } else {
      px[i] = tr;
      px[i + 1] = tg;
      px[i + 2] = tb;
    }
    px[i + 3] = outA;
  }
  tctx.putImageData(data, 0, 0);
  return c;
}

export class ImageStore {
  constructor(onLoad) {
    this.onLoad = onLoad;
    this.raw = new Map();
    this.tinted = new Map();
  }
  get(asset, argb, blend) {
    let entry = this.raw.get(asset);
    if (!entry) {
      entry = { img: null, ready: false };
      this.raw.set(asset, entry);
      const img = new Image();
      img.decoding = "async";
      img.onload = () => { entry.img = img; entry.ready = true; this.onLoad(); };
      img.src = asset;
      return null;
    }
    if (!entry.ready || !entry.img || entry.img.naturalWidth === 0) return null;
    if (argb === 0) return entry.img;
    const key = `${asset}@${argb}:${blend}`;
    let out = this.tinted.get(key);
    if (!out) {
      if (this.tinted.size >= 48) this.tinted.delete(this.tinted.keys().next().value);
      out = tintImage(entry.img, argb, blend);
      this.tinted.set(key, out);
    }
    return out;
  }
}

class TextMeasurer {
  constructor() {
    this.canvas = document.createElement("canvas");
    this.ctx = this.canvas.getContext("2d");
    this.cache = new Map();
  }
  clear() { this.cache.clear(); }
  measure(family, weight, size, spacing, text) {
    const key = `${family}|${weight}|${size}|${spacing}|${text}`;
    const hit = this.cache.get(key);
    if (hit) return hit;
    this.ctx.font = cssFont(family, weight, size);
    const bar = this.ctx.measureText("|");
    const full = this.ctx.measureText(`${text}|`);
    const count = spacing !== 0 ? graphemes(text).length : 0;
    const w = Math.max(0, full.width - bar.width) + spacing * count;
    const ascent = full.fontBoundingBoxAscent || size * 0.88;
    const descent = full.fontBoundingBoxDescent || size * 0.24;
    const out = `${Math.round(w * 1000)}\t${Math.round(ascent * 1000)}\t${Math.round(descent * 1000)}`;
    if (this.cache.size > 4096) this.cache.clear();
    this.cache.set(key, out);
    return out;
  }
}

function drawShadow(ctx, x, y, w, h, radius, elevation, argb) {
  const pull = w > 1 && h > 1 && (radius === 0 || radius > 0.5) ? 0.5 : 0;
  for (const l of SHADOW_LIGHTS) {
    const blur = Math.max(0, (l.sigma * elevation - 0.5) / 0.288675);
    const spread = l.spread * elevation + pull;
    const sx = x + pull - spread;
    const sy = y + pull - spread;
    const sw = Math.max(0, w - 2 * pull + 2 * spread);
    const sh = Math.max(0, h - 2 * pull + 2 * spread);
    const sr = Math.max(0, radius - pull + spread);
    ctx.save();
    ctx.shadowColor = argbCss(argb, l.alpha);
    ctx.shadowBlur = blur * 2;
    ctx.shadowOffsetX = 0;
    ctx.shadowOffsetY = l.fall * elevation;
    ctx.fillStyle = argbCss(argb, l.alpha);
    rrectPath(ctx, sx, sy, sw, sh, sr, sr, sr, sr);
    ctx.fill();
    ctx.restore();
  }
}

function drawTextOp(ctx, p) {
  const x = +p[1], y = +p[2], size = +p[3], argb = +p[4];
  const code = +p[5], weight = +p[6], spacing = +p[7], baseline = +p[8];
  const family = p[9], text = p.slice(10).join("\t");
  if (code !== 0) { drawIcon(ctx, code, x, y, size, argb); return; }
  ctx.font = cssFont(family, weight, size);
  ctx.fillStyle = argbCss(argb);
  ctx.textBaseline = "alphabetic";
  const by = y + baseline;
  if (spacing === 0) { ctx.fillText(text, x, by); return; }
  const chars = graphemes(text);
  let prefix = "";
  const origin = x + spacing * 0.5;
  for (let i = 0; i < chars.length; i++) {
    const ch = chars[i];
    prefix += ch;
    const advThrough = ctx.measureText(`${prefix}|`).width - ctx.measureText("|").width;
    const advCh = ctx.measureText(`${ch}|`).width - ctx.measureText("|").width;
    ctx.fillText(ch, origin + advThrough - advCh + spacing * i, by);
  }
}

function drawImageOp(ctx, images, p) {
  const x = +p[1], y = +p[2], w = +p[3], h = +p[4], opacity = +p[5];
  if (opacity <= 0 || w <= 0 || h <= 0) return;
  const tint = +p[6], blend = +p[7], fit = +p[8], repeat = +p[9];
  const ax = +p[10], ay = +p[11], asset = p.slice(12).join("\t");
  const bmp = images.get(asset, tint, blend);
  if (!bmp) return;
  const bw = bmp.naturalWidth || bmp.width;
  const bh = bmp.naturalHeight || bmp.height;
  const r = fitRect(bw, bh, x, y, w, h, fit, ax, ay);
  ctx.save();
  if (opacity < 1) ctx.globalAlpha *= opacity;
  if (repeat === 0) {
    ctx.drawImage(bmp, r.sx, r.sy, r.sw, r.sh, r.dx, r.dy, r.dw, r.dh);
  } else {
    ctx.beginPath(); ctx.rect(x, y, w, h); ctx.clip();
    const repX = repeat === 1 || repeat === 2;
    const repY = repeat === 1 || repeat === 3;
    let sx0 = r.dx, sy0 = r.dy;
    if (repX && r.dw > 0.5) while (sx0 > x) sx0 -= r.dw;
    if (repY && r.dh > 0.5) while (sy0 > y) sy0 -= r.dh;
    const ex = repX ? x + w : sx0 + r.dw;
    const ey = repY ? y + h : sy0 + r.dh;
    for (let cy = sy0, gy = 0; cy < ey && gy < 64; cy += r.dh, gy++) {
      for (let cx = sx0, gx = 0; cx < ex && gx < 64; cx += r.dw, gx++) {
        ctx.drawImage(bmp, r.sx, r.sy, r.sw, r.sh, cx, cy, r.dw, r.dh);
      }
    }
  }
  ctx.restore();
}

function drawGradientOp(ctx, p) {
  const x = +p[1], y = +p[2], w = +p[3], h = +p[4], radius = +p[5];
  const bx = +p[6], by = +p[7], ex = +p[8], ey = +p[9];
  const stops = (p[10] || "").split(",").filter(Boolean);
  if (stops.length < 2) return;
  const grad = ctx.createLinearGradient(
    x + (bx + 1) * w * 0.5, y + (by + 1) * h * 0.5,
    x + (ex + 1) * w * 0.5, y + (ey + 1) * h * 0.5
  );
  for (const s of stops) {
    const [off, argb] = s.split(":");
    grad.addColorStop(Math.max(0, Math.min(1, +off)), argbCss(+argb));
  }
  ctx.fillStyle = grad;
  rrectPath(ctx, x, y, w, h, radius, radius, radius, radius);
  ctx.fill();
}

function drawLayerOp(ctx, p) {
  const kind = +p[1], a = +p[2], b = +p[3], c = +p[4], d = +p[5];
  const e = +p[6], f = +p[7], g = +p[8], h = +p[9], color = +p[10];
  if (kind === 0) { ctx.restore(); return; }
  ctx.save();
  if (kind === 1) { ctx.beginPath(); ctx.rect(a, b, c, d); ctx.clip(); }
  else if (kind === 2) { rrectPath(ctx, a, b, c, d, e, f, g, h); ctx.clip(); }
  else if (kind === 3) { ctx.globalAlpha *= Math.max(0, Math.min(1, a)); }
  else if (kind === 4) { ctx.transform(a, b, c, d, e, f); }
  else if (kind === 5) {
    ctx.shadowOffsetX = a; ctx.shadowOffsetY = b;
    ctx.shadowBlur = c * 2; ctx.shadowColor = argbCss(color);
  } else if (kind === 6 && c > 0 && d > 0) {
    ctx.beginPath(); ctx.ellipse(a + c * 0.5, b + d * 0.5, c * 0.5, d * 0.5, 0, 0, Math.PI * 2); ctx.clip();
  }
}

export function paintOps(ctx, ops, images, width, height) {
  ctx.save();
  ctx.clearRect(0, 0, width, height);
  for (const line of ops) {
    const p = line.split("\t");
    const tag = p[0];
    if (tag === "R") {
      const r = +p[5];
      ctx.fillStyle = argbCss(+p[6]);
      rrectPath(ctx, +p[1], +p[2], +p[3], +p[4], r, r, r, r);
      ctx.fill();
    } else if (tag === "S") {
      const sw = +p[6], argb = +p[7];
      if (sw > 0 && ((argb >>> 24) & 255) > 0) {
        const r = Math.max(0, +p[5] - sw * 0.5);
        ctx.strokeStyle = argbCss(argb);
        ctx.lineWidth = sw;
        rrectPath(ctx, +p[1] + sw * 0.5, +p[2] + sw * 0.5, Math.max(0, +p[3] - sw), Math.max(0, +p[4] - sw), r, r, r, r);
        ctx.stroke();
      }
    } else if (tag === "H") {
      drawShadow(ctx, +p[1], +p[2], +p[3], +p[4], +p[5], +p[6], +p[7]);
    } else if (tag === "O") {
      ctx.fillStyle = argbCss(+p[4]);
      ctx.beginPath(); ctx.arc(+p[1], +p[2], +p[3], 0, Math.PI * 2); ctx.fill();
    } else if (tag === "T") {
      drawTextOp(ctx, p);
    } else if (tag === "I") {
      drawImageOp(ctx, images, p);
    } else if (tag === "G") {
      drawGradientOp(ctx, p);
    } else if (tag === "L") {
      drawLayerOp(ctx, p);
    }
  }
  ctx.restore();
}

export async function loadFonts() {
  await Promise.allSettled(FONTS.map(async ([family, url, weight]) => {
    const face = new FontFace(family, `url(${url})`, { weight });
    const loaded = await face.load();
    document.fonts.add(loaded);
  }));
}

function createWasi(getMem, getMeasure) {
  const enc = new TextEncoder();
  const files = new Map();
  let nextFd = 10;
  return {
    environ_get: () => 0,
    environ_sizes_get: (c, b) => {
      const v = new DataView(getMem().buffer);
      v.setUint32(c, 0, true); v.setUint32(b, 0, true);
      return 0;
    },
    fd_prestat_get: (fd, buf) => {
      if (fd !== 3) return WASI_EBADF;
      const v = new DataView(getMem().buffer);
      v.setUint8(buf, 0); v.setUint32(buf + 4, 1, true);
      return 0;
    },
    fd_prestat_dir_name: (fd, ptr) => {
      if (fd !== 3) return WASI_EBADF;
      new Uint8Array(getMem().buffer, ptr, 1).set(enc.encode("."));
      return 0;
    },
    path_open: (_d, _df, _p, _pl, _of, _rb, _ri, _ff, fdOut) => {
      const fd = nextFd++;
      files.set(fd, { data: enc.encode(getMeasure()), pos: 0 });
      new DataView(getMem().buffer).setUint32(fdOut, fd, true);
      return 0;
    },
    fd_read: (fd, iovs, len, nread) => {
      const f = files.get(fd);
      if (!f) return WASI_EBADF;
      const mem = getMem();
      const v = new DataView(mem.buffer);
      let total = 0;
      for (let i = 0; i < len; i++) {
        const ptr = v.getUint32(iovs + i * 8, true);
        const cap = v.getUint32(iovs + i * 8 + 4, true);
        const n = Math.min(cap, f.data.length - f.pos);
        if (n > 0) {
          new Uint8Array(mem.buffer, ptr, n).set(f.data.subarray(f.pos, f.pos + n));
          f.pos += n; total += n;
        }
      }
      v.setUint32(nread, total, true);
      return 0;
    },
    fd_seek: (fd, offset, whence, outPtr) => {
      const f = files.get(fd);
      if (!f) return WASI_EBADF;
      const off = Number(offset);
      f.pos = whence === 0 ? off : whence === 1 ? f.pos + off : f.data.length + off;
      new DataView(getMem().buffer).setBigUint64(outPtr, BigInt(f.pos), true);
      return 0;
    },
    fd_fdstat_get: (fd, stat) => {
      const v = new DataView(getMem().buffer);
      v.setUint8(stat, fd === 3 ? 3 : 4);
      v.setUint16(stat + 2, 0, true);
      v.setBigUint64(stat + 8, 0xffffffffn, true);
      v.setBigUint64(stat + 16, 0xffffffffn, true);
      return 0;
    },
    fd_fdstat_set_flags: () => 0,
    fd_close: (fd) => { files.delete(fd); return 0; },
    fd_write: (_fd, iovs, len, nwritten) => {
      const v = new DataView(getMem().buffer);
      let total = 0;
      for (let i = 0; i < len; i++) total += v.getUint32(iovs + i * 8 + 4, true);
      v.setUint32(nwritten, total, true);
      return 0;
    },
    proc_exit: () => {},
  };
}

async function instantiateWasm(url, imports) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status} loading ${url}`);
  try {
    if (WebAssembly.instantiateStreaming) {
      return (await WebAssembly.instantiateStreaming(res.clone(), imports)).instance;
    }
  } catch { /* fallback to ArrayBuffer when MIME type is not application/wasm */ }
  return (await WebAssembly.instantiate(await res.arrayBuffer(), imports)).instance;
}

/** Turns the pointer events of `canvas` into the taps and drags `dispatch` sends to the app. */
export function listenToPointer(canvas, toLogical, dispatch) {
  let down = false, dragged = false, startX = 0, startY = 0, dx = 0, dy = 0;
  const moveTo = (e) => {
    const pt = toLogical(e);
    dx = pt.x - startX; dy = pt.y - startY;
    dragged ||= dx * dx + dy * dy >= DRAG_SQ;
    return pt;
  };
  canvas.addEventListener("pointerdown", (e) => {
    const pt = toLogical(e);
    startX = pt.x; startY = pt.y; down = true; dragged = false;
    canvas.setPointerCapture(e.pointerId);
  });
  canvas.addEventListener("pointermove", (e) => {
    if (!down) return;
    moveTo(e);
    if (dragged) dispatch(false, 0, 0, dx, dy, true);
  });
  canvas.addEventListener("pointerup", (e) => {
    if (!down) return;
    down = false;
    const pt = moveTo(e);
    if (dragged) dispatch(false, 0, 0, dx, dy, false);
    else dispatch(true, pt.x, pt.y, 0, 0, false);
  });
  // The browser took the pointer away: a drag ends where it is, and a press is no tap.
  canvas.addEventListener("pointercancel", () => {
    if (down && dragged) dispatch(false, 0, 0, dx, dy, false);
    down = false;
  });
}

export async function mountWonderous(root, options = {}) {
  const canvas = root.querySelector("canvas");
  const progress = root.querySelector("progress");
  const errorBox = root.querySelector("[data-wasm-error]");
  const statusEl = root.querySelector("[data-wasm-status]");
  const logicalW = Number(canvas.dataset.logicalWidth) || 390;
  const logicalH = Number(canvas.dataset.logicalHeight) || 844;
  const wasmUrl = options.wasmUrl || canvas.dataset.wasmSrc || "wasm/wonderous.wasm";
  const radioName = options.radioName ?? (root.dataset.flavorRadios || "");
  const dragWheel = canvas.dataset.scrollMode === "drag";
  let overrideFlavor = null;

  const currentFlavor = () => {
    if (overrideFlavor !== null) return overrideFlavor;
    if (!radioName) return 0;
    const checked = document.querySelector(`input[name="${radioName}"]:checked`);
    return checked && checked.id in FLAVOR_IDS ? FLAVOR_IDS[checked.id] : 0;
  };

  const ctx = canvas.getContext("2d");
  const measurer = new TextMeasurer();
  const dec = new TextDecoder();
  const enc = new TextEncoder();
  let mem = null;
  let inst = null;
  let ops = [];
  let scheduled = false;
  let rafId = 0;
  let paused = false;
  let lastMeasure = "10000\t12000\t3000";
  let repaintPending = false;

  const schedulePaint = () => {
    if (repaintPending || paused || !ops.length) return;
    repaintPending = true;
    requestAnimationFrame(() => { repaintPending = false; paint(); });
  };
  const images = new ImageStore(schedulePaint);

  function readCString(ptr) {
    const bytes = new Uint8Array(mem.buffer);
    let end = ptr;
    while (bytes[end] !== 0) end++;
    return dec.decode(bytes.subarray(ptr, end));
  }

  function resizeCanvas() {
    const dpr = Math.min(window.devicePixelRatio || 1, 3);
    canvas.width = Math.round(logicalW * dpr);
    canvas.height = Math.round(logicalH * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function paint() {
    resizeCanvas();
    paintOps(ctx, ops, images, logicalW, logicalH);
  }

  function scheduleTick() {
    if (rafId || paused || !scheduled) return;
    rafId = requestAnimationFrame(() => {
      rafId = 0;
      if (!paused) dispatch(false, 0, 0, 0, 0, false);
    });
  }

  function dispatch(tapped, x, y, dx, dy, moving) {
    if (!inst) return;
    const ms = Math.round(performance.now());
    const req = [
      Math.round(logicalW * 1000), Math.round(logicalH * 1000), tapped ? 1 : 0,
      Math.round(x * 1000), Math.round(y * 1000), ms,
      Math.round(dx * 1000), Math.round(dy * 1000), moving ? 1 : 0,
      currentFlavor(),
    ].join("\t");
    const bytes = enc.encode(`${req}\0`);
    const ptr = Number(inst.exports.osp_alloc(BigInt(bytes.length)));
    new Uint8Array(mem.buffer, ptr, bytes.length).set(bytes);
    inst.exports.osprey_web_dispatch(ptr);
    inst.exports.osp_release(ptr);
    paint();
    if (scheduled) scheduleTick();
  }

  function swipe(dx, dy) {
    for (let s = 1; s <= 5; s++) dispatch(false, 0, 0, (dx * s) / 5, (dy * s) / 5, true);
    dispatch(false, 0, 0, dx, dy, false);
  }

  const imports = {
    wasi_snapshot_preview1: createWasi(() => mem, () => lastMeasure),
    osprey_web: {
      command: (ptr) => {
        const s = readCString(ptr);
        if (s === "B") { ops = []; return; }
        if (s.startsWith("M\t")) {
          const p = s.split("\t");
          lastMeasure = measurer.measure(p[1], +p[2], +p[3], +p[4], p.slice(5).join("\t"));
          return;
        }
        ops.push(s);
      },
      render: (ptr) => { scheduled = readCString(ptr) === "1"; },
    },
  };

  async function bootFromBytes(bytes) {
    if (rafId) { cancelAnimationFrame(rafId); rafId = 0; }
    scheduled = false;
    ops = [];
    const { instance } = await WebAssembly.instantiate(bytes, imports);
    inst = instance;
    mem = inst.exports.memory;
    inst.exports._start();
    if (errorBox) { errorBox.hidden = true; errorBox.textContent = ""; }
    if (progress) progress.hidden = true;
    dispatch(false, 0, 0, 0, 0, false);
  }

  try {
    await loadFonts();
    measurer.clear();
    if (options.wasmBytes) {
      await bootFromBytes(options.wasmBytes);
    } else {
      inst = await instantiateWasm(wasmUrl, imports);
      mem = inst.exports.memory;
      inst.exports._start();
      if (progress) progress.hidden = true;
      dispatch(false, 0, 0, 0, 0, false);
    }
    if (statusEl) {
      statusEl.textContent = radioName
        ? `Live ${FLAVOR_LABELS[currentFlavor()]} WebAssembly canvas ready.`
        : "Interactive Wonderous WebAssembly canvas ready.";
    }
  } catch (err) {
    if (progress) progress.hidden = true;
    if (errorBox) {
      errorBox.hidden = false;
      const hint = String(err.message).includes("404")
        ? " Run `make website-serve` (or `make _website` and serve `target/website/`)."
        : "";
      errorBox.textContent = `Could not start the WebAssembly build (${err.message}).${hint}`;
    }
    return null;
  }

  if (radioName) {
    document.querySelectorAll(`input[name="${radioName}"]`).forEach((input) => {
      input.addEventListener("change", () => {
        dispatch(false, 0, 0, 0, 0, false);
        if (statusEl) statusEl.textContent = `Switched live canvas to ${FLAVOR_LABELS[currentFlavor()]} flavor.`;
      });
    });
  }

  // Pointer drag and tap matching src/osprey/hosts/ferroui/native/host.c.
  const toLogical = (e) => {
    const rect = canvas.getBoundingClientRect();
    return {
      x: ((e.clientX - rect.left) / rect.width) * logicalW,
      y: ((e.clientY - rect.top) / rect.height) * logicalH,
    };
  };
  listenToPointer(canvas, toLogical, dispatch);

  // Mouse wheel / trackpad scroll translates into smooth drag offsets for scrollable apps.
  if (dragWheel) {
    let wheelDx = 0, wheelDy = 0, wheelTimer = 0;
    canvas.addEventListener("wheel", (e) => {
      e.preventDefault();
      wheelDx -= e.deltaX;
      wheelDy -= e.deltaY;
      dispatch(false, 0, 0, wheelDx, wheelDy, true);
      clearTimeout(wheelTimer);
      wheelTimer = setTimeout(() => {
        dispatch(false, 0, 0, wheelDx, wheelDy, false);
        wheelDx = 0; wheelDy = 0;
      }, 110);
    }, { passive: false });
  }

  // Keyboard & accessible control bar actions.
  const trigger = (action) => {
    if (action === "prev") swipe(180, 0);
    else if (action === "next") swipe(-180, 0);
    else if (action === "open") swipe(0, -230);
    else if (action === "home") dispatch(true, 48, logicalH - 36, 0, 0, false);
    else if (action === "scroll-down") swipe(0, -240);
    else if (action === "scroll-up") swipe(0, 240);
  };
  root.querySelectorAll("[data-wasm-action]").forEach((btn) => {
    btn.addEventListener("click", () => trigger(btn.dataset.wasmAction));
  });
  canvas.addEventListener("keydown", (e) => {
    if (e.key === "ArrowLeft") { e.preventDefault(); trigger("prev"); }
    else if (e.key === "ArrowRight") { e.preventDefault(); trigger("next"); }
    else if (e.key === "Enter" || e.key === "ArrowUp") { e.preventDefault(); trigger("open"); }
    else if (e.key === "Escape") { e.preventDefault(); trigger("home"); }
    else if (e.key === "ArrowDown") { e.preventDefault(); trigger("scroll-down"); }
  });

  // Pause background animation when scrolled off-screen or in a hidden tab.
  const setPaused = (next) => {
    paused = next;
    if (paused && rafId) { cancelAnimationFrame(rafId); rafId = 0; }
    else if (!paused && scheduled) scheduleTick();
  };
  if ("contentVisibility" in document.documentElement.style) {
    root.addEventListener("contentvisibilityautostatechange", (e) => setPaused(e.skipped));
  } else if ("IntersectionObserver" in window) {
    new IntersectionObserver((entries) => {
      for (const entry of entries) setPaused(!entry.isIntersecting);
    }, { rootMargin: "200px" }).observe(root);
  }
  document.addEventListener("visibilitychange", () => setPaused(document.hidden));

  return {
    reloadBytes: bootFromBytes,
    setFlavor(id) {
      overrideFlavor = id;
      dispatch(false, 0, 0, 0, 0, false);
    },
    redraw() { dispatch(false, 0, 0, 0, 0, false); },
  };
}

document.querySelectorAll("[data-wonderous-wasm]").forEach((el) => {
  mountWonderous(el);
});
