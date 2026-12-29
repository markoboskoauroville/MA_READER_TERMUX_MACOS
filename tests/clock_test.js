// The word clock of the Termux edition, taken out of the installer itself: node tests/clock_test.js
// It must stand still without sound, follow the sound, never step back on a small correction, and obey a jump.
const fs = require("fs"), path = require("path");
const s = fs.readFileSync(process.argv[2] || path.join(__dirname, "..", "3sh_i_ma_reader_v3_termux.sh"), "utf8");
const a = s.indexOf("const CLOCK_HOLD"), b = s.indexOf("const CLK = mkClock();");
let now = 0, bad = 0;
const ok = (n, c, more = "") => { console.log(c ? "ok  " : "FAIL", n, more); if (!c) bad++; };
if (a < 0 || b < a) { console.log("FAIL the clock is not in the installer"); process.exit(1); }
const { mkClock, clkReset, clkSample } = new Function("performance", s.slice(a, b) + "return {mkClock, clkReset, clkSample};")({ now: () => now });
const frames = (c, ms, f, rate = 1.35) => { const out = []; for (let t = 0; t < ms; t += 16) { now += 16; out.push(clkSample(c, f(t), rate, true)); } return out; };
const c = mkClock(); now = 1000; clkReset(c, 0);
ok("no sound for 10 s: no word moves", Math.max(...frames(c, 10000, () => 0)) === 0 && !c.moved);
// a coarse clock: a new currentTime only every 250 ms, and a sluggish first half second
const real = t => t < 100 ? 0 : t < 400 ? 0.28 : 0.28 + (t - 400) / 1000 * 1.35, seen = t => real(Math.floor(t / 250) * 250);
const p = frames(c, 6000, seen);
ok("never steps back", p.every((x, i) => !i || x >= p[i - 1]));
ok("stays with the sound", Math.abs(p[p.length - 1] - real(5984)) < 0.2, (p[p.length - 1] - real(5984)).toFixed(3) + " s off");
const q = frames(c, 5000, () => seen(5984));
ok("the sound stalls: the word waits", q[q.length - 1] - q[0] < 0.75, (q[q.length - 1] - q[0]).toFixed(2) + " s further");
frames(c, 32, () => 2); ok("a jump back is obeyed", Math.abs(c.pred - 2) < 0.1);
clkReset(c, 3); ok("resume waits for the sound", Math.max(...frames(c, 2000, () => 3)) === 3 && !c.moved);
process.exit(bad ? 1 : 0);
