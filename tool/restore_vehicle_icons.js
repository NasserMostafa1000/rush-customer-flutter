const { createCanvas, loadImage } = require('E:/Rush/_rush_orders_flow/node_modules/canvas');
const fs = require('fs');

async function extract(src, out, sx, sy, sw, sh) {
  const img = await loadImage(src);
  const c = createCanvas(sw, sh);
  const ctx = c.getContext('2d');
  ctx.drawImage(img, sx, sy, sw, sh, 0, 0, sw, sh);
  const id = ctx.getImageData(0, 0, sw, sh);
  const d = id.data;
  const isBg = (i) => {
    const r = d[i];
    const g = d[i + 1];
    const b = d[i + 2];
    const a = d[i + 3];
    return a < 10 || (r >= 250 && g >= 250 && b >= 248);
  };
  const vis = new Uint8Array(sw * sh);
  const q = [];
  const enq = (x, y) => {
    if (x < 0 || y < 0 || x >= sw || y >= sh) return;
    const i = y * sw + x;
    if (vis[i]) return;
    if (!isBg(i * 4)) return;
    vis[i] = 1;
    q.push(i);
  };
  for (let x = 0; x < sw; x++) {
    enq(x, 0);
    enq(x, sh - 1);
  }
  for (let y = 0; y < sh; y++) {
    enq(0, y);
    enq(sw - 1, y);
  }
  while (q.length) {
    const i = q.shift();
    const x = i % sw;
    const y = (i / sw) | 0;
    d[i * 4 + 3] = 0;
    enq(x + 1, y);
    enq(x - 1, y);
    enq(x, y + 1);
    enq(x, y - 1);
  }
  for (let y = 0; y < Math.min(24, sh); y++) {
    for (let x = Math.max(0, sw - 36); x < sw; x++) {
      const i = (y * sw + x) * 4;
      if (d[i + 3] < 10) continue;
      const r = d[i];
      const g = d[i + 1];
      const b = d[i + 2];
      const max = Math.max(r, g, b);
      const min = Math.min(r, g, b);
      if (max - min < 25 && max > 140) d[i + 3] = 0;
    }
  }
  ctx.putImageData(id, 0, 0);

  let minX = sw;
  let minY = sh;
  let maxX = 0;
  let maxY = 0;
  for (let y = 0; y < sh; y++) {
    for (let x = 0; x < sw; x++) {
      if (d[(y * sw + x) * 4 + 3] > 50) {
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }
  const cw = maxX - minX + 1;
  const ch = maxY - minY + 1;
  const outS = 512;
  const canvas = createCanvas(outS, outS);
  const g = canvas.getContext('2d');
  g.clearRect(0, 0, outS, outS);
  const pad = 0.02;
  const scale = Math.min((outS * (1 - 2 * pad)) / cw, (outS * (1 - 2 * pad)) / ch);
  g.drawImage(
    c,
    minX,
    minY,
    cw,
    ch,
    (outS - cw * scale) / 2,
    (outS - ch * scale) / 2,
    cw * scale,
    ch * scale,
  );
  fs.writeFileSync(out, canvas.toBuffer('image/png'));
  console.log('wrote', out, fs.statSync(out).size);
}

(async () => {
  const strip = 'E:/Rush/delivery_app/design/figma_send_receive/crops/vehicle_strip.png';
  // Title text on strip starts ~y87 — keep crop below that.
  await extract(strip, 'E:/Rush/delivery_app/assets/icons/services/motorcycle.png', 38, 8, 190, 72);
  await extract(strip, 'E:/Rush/delivery_app/assets/icons/services/car.png', 282, 5, 190, 74);

  for (const name of ['car', 'motorcycle']) {
    const img = await loadImage(`E:/Rush/delivery_app/assets/icons/services/${name}.png`);
    const c = createCanvas(420, 520);
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#F7F7F5';
    ctx.fillRect(0, 0, 420, 520);
    ctx.fillStyle = '#fff';
    ctx.beginPath();
    ctx.roundRect(30, 30, 360, 460, 20);
    ctx.fill();
    ctx.strokeStyle = '#E4E4E7';
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.drawImage(img, 70, 60, 280, 280);
    ctx.fillStyle = '#18181B';
    ctx.font = 'bold 26px sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText(name === 'car' ? 'Car' : 'Motorcycle', 210, 380);
    ctx.fillStyle = '#71717A';
    ctx.font = '14px sans-serif';
    ctx.fillText(
      name === 'car' ? 'Ideal for larger packages.' : 'Best for small packages',
      210,
      410,
    );
    fs.writeFileSync(`E:/Rush/_qa2_${name}.png`, c.toBuffer('image/png'));
  }
})();
