const el = document.querySelector("canvas"),
  ctx = el.getContext("2d"),
  btn = document.querySelector("#full");
function resize() {
  el.width = innerWidth * devicePixelRatio;
  el.height = innerHeight * devicePixelRatio;
  const scale = Math.min(
    el.width / (innerHeight > innerWidth ? 520 : 1084),
    el.height / 610,
  );
  ctx.setTransform(
    scale,
    0,
    0,
    scale,
    el.width / 2 - 450 * scale,
    el.height / 2 - 305 * scale,
  );
  ctx.textAlign = "center";
  ctx.textBaseline = "middle";
}
resize();
onresize = () => {
  resize();
  draw(clock);
};
const controls = document.querySelector("nav");
const pause = document.querySelector("#pause");
const flakes = document.querySelector("#snow");
let paused =
  matchMedia("(prefers-reduced-motion: reduce)").matches && !controls.hidden;
let snowOn = true,
  clock = 0,
  previous = 0;
function labels() {
  pause.textContent = paused ? "Play" : "Pause";
  flakes.textContent = snowOn ? "Snow on" : "Snow off";
  flakes.setAttribute("aria-pressed", String(snowOn));
}
labels();
pause.onclick = () => {
  paused = !paused;
  labels();
};
flakes.onclick = () => {
  snowOn = !snowOn;
  labels();
  draw(clock);
};
btn.onclick = async () => {
  try {
    await document.documentElement.requestFullscreen();
  } catch {
    btn.textContent = "Use browser full screen";
  }
};
window.addEventListener("keydown", (e) => {
  if (e.code === "Space" && e.target.tagName !== "BUTTON") {
    e.preventDefault();
    pause.click();
  }
});
function put(x, y, c, color, size, glow = 0) {
  ctx.fillStyle = color;
  ctx.font = "bold " + size + "px Menlo,monospace";
  ctx.shadowColor = color;
  ctx.shadowBlur = glow;
  ctx.fillText(c, x, y);
  if (glow > 6) {
    ctx.shadowBlur = glow * 0.42;
    ctx.fillText(c, x, y);
  }
}
const { sin, cos, min, max, PI } = Math;
function mix(a, b, v) {
  return (
    "rgb(" + a.map((e, i) => Math.round(e + (b[i] - e) * v)).join(",") + ")"
  );
}
let last = -100;
function animate(ms) {
  requestAnimationFrame(animate);
  if (ms - last < 32) return;
  if (!paused) clock += Math.min(100, ms - previous);
  previous = ms;
  if (!paused || last < 0) draw(clock);
  last = ms;
}
function draw(ms) {
  const t = (ms * PI) / 2400;
  ctx.save();
  ctx.resetTransform();
  ctx.clearRect(0, 0, el.width, el.height);
  ctx.restore();
  fixed.forEach((a) => put(...a));
  if (snowOn)
    for (const [x, y, c, r, p] of snow) {
      let h = (y + (ms * 510) / 14300) % 510,
        w = x + 10 * sin(t + p);
      let v = min(
        1,
        h / 22,
        (510 - h) / 35,
        max(0, (Math.abs(w - 450) - min(222, 55 + h * 0.4)) / 30),
      );
      if (h > 359 && Math.abs(w - 450) > 265) v *= max(0, (407 - h) / 48);
      if (v > 0)
        put(
          w,
          h,
          c,
          mix(
            [6, 14, 30],
            [156, 205, 252],
            v * (0.25 + 0.65 * (0.5 + 0.5 * cos(p + 2 * t))),
          ),
          r,
        );
    }
  lamps.forEach(([x, y, c], k) => {
    const v = (0.5 + 0.5 * cos(t * (2 + (k % 3)) + k * 2.39)) ** 1.65,
      col = colors[k % 5];
    put(x, y, c, mix([19, 90, 78], col, min(1, 1.5 * v)), 19, v * 23);
    if (v > 0.55) put(x, y, c, mix(col, [255, 255, 255], (v - 0.55) * 1.6), 19);
  });
  let v = (0.5 + 0.5 * cos(2 * t)) ** 1.6;
  star.forEach((s, i) =>
    [...s].forEach((c, j) => {
      let x = 450 + (j - (s.length - 1) / 2) * 8.5,
        y = 18 + i * 12;
      put(x, y, c, "#ffa720", 15, 2 + 24 * v);
      put(x, y, c, mix([226, 142, 24], [255, 255, 212], v), 15);
    }),
  );
}
requestAnimationFrame(animate);
