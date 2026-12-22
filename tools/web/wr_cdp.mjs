// Runs the GMWebRTC HTML5 export in headless Edge and collects the console.
//   node tools/web/wr_cdp.mjs <url> <outdir> <plan.json>
// EDGE_ARGS: Edge's drawing flags (default: the graphics card; two software-drawn Edges at once were too slow)
// plan.json: {"pre": [steps run before the page loads], "steps": [steps run after]}. Steps:
//   {"wait": ms}
//   {"cdp": ["Domain.method", {params}]}   any DevTools command (sensor overrides: Emulation.setSensorOverrideEnabled,
//                                          Emulation.setSensorOverrideReadings, DeviceOrientation.setDeviceOrientationOverride)
//   {"before": "file.js"}                  a script of this folder that runs before the page's own
//   {"eval": "js"}                          result to console.txt
//   {"click": [x, y]}                       mouse click (CSS pixels)
//   {"shot": "name"}                        screenshot -> name.png
//   {"until": "text", "timeout": ms}        wait until a console line contains text
// Writes <outdir>/console.txt. Based on GameNetworkingSockets/tools/html5_check/cdp.mjs.
import { spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const [url, out, planFile] = process.argv.slice(2);
const plan = JSON.parse(fs.readFileSync(planFile, "utf8"));
fs.mkdirSync(out, { recursive: true });
// EDGE_PORT: the debugging port of an Edge that runs already, on this machine or at the other end of a tunnel
const port = process.env.EDGE_PORT || 9340 + Math.floor(Math.random() * 50);
const profile = path.join(out, "profile_" + Date.now());
const edge = process.env.EDGE_PORT ? { kill() { send("Browser.close").catch(() => {}); } } : spawn("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", [
  "--headless=new", `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "--no-first-run",
  ...(process.env.EDGE_ARGS || "--use-angle=d3d11 --enable-gpu").split(" "), "--mute-audio", "--window-size=1280,720", "about:blank"],
  { stdio: "ignore" });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const logs = [];
// never leave a headless Edge behind
setTimeout(() => { logs.push("[timeout] whole run"); fs.writeFileSync(path.join(out, "console.txt"), logs.join(String.fromCharCode(10))); edge.kill(); process.exit(1); }, plan.timeout || 150000);
let target;
for (let i = 0; i < 150 && !target; i++) {
  await sleep(200);
  try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === "page"); } catch {}
}
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener("open", r));
let id = 0; const pending = new Map();
ws.addEventListener("message", (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  if (msg.method === "Runtime.consoleAPICalled")
    logs.push(`[${msg.params.type}] ` + msg.params.args.map((a) => a.value ?? a.description ?? "").join(" "));
  if (msg.method === "Runtime.exceptionThrown")
    logs.push("[exception] " + (msg.params.exceptionDetails.exception?.description || msg.params.exceptionDetails.text));
});
const send = (method, params = {}) => new Promise((r) => { const i = ++id; pending.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
const mouse = async (type, x, y) => send("Input.dispatchMouseEvent", { type, x, y, button: "left", clickCount: 1 });

async function run(steps) {
  for (const s of steps) {
    if (s.wait) await sleep(s.wait);
    if (s.cdp) {
      const r = await send(s.cdp[0], s.cdp[1] || {});
      if (r.error) logs.push(`[cdp-error] ${s.cdp[0]}: ${JSON.stringify(r.error)}`);
    }
    if (s.before) await send("Page.addScriptToEvaluateOnNewDocument", { source: fs.readFileSync(path.join(path.dirname(planFile), s.before), "utf8") });
    if (s.eval) {
      const r = await send("Runtime.evaluate", { expression: s.eval, awaitPromise: true, returnByValue: true });
      logs.push("[eval] " + JSON.stringify(r.result?.result?.value ?? r.result?.exceptionDetails?.text));
    }
    if (s.click) { await mouse("mouseMoved", ...s.click); await sleep(50); await mouse("mousePressed", ...s.click); await sleep(400); await mouse("mouseReleased", ...s.click); }
    if (s.until) {
      const t0 = Date.now();
      while (!logs.some((l) => l.includes(s.until)) && Date.now() - t0 < (s.timeout || 60000)) await sleep(250);
      if (!logs.some((l) => l.includes(s.until))) logs.push(`[timeout] waiting for "${s.until}"`);
    }
    if (s.save) {
      const r = await send("Runtime.evaluate", { expression: s.save[1], awaitPromise: true, returnByValue: true });
      if (r.result?.result?.value) fs.writeFileSync(path.join(out, s.save[0]), Buffer.from(r.result.result.value, "base64"));
      else logs.push("[eval] " + JSON.stringify(r.result?.exceptionDetails ?? r));
    }
    if (s.shot) {
      const r = await send("Page.captureScreenshot", { format: "png" });
      if (r.result?.data) fs.writeFileSync(path.join(out, s.shot + ".png"), Buffer.from(r.result.data, "base64"));
    }
  }
}

await send("Runtime.enable"); await send("Page.enable");
await send("Emulation.setDeviceMetricsOverride", { width: plan.size?.[0] ?? 1280, height: plan.size?.[1] ?? 720, deviceScaleFactor: 1, mobile: false });
await run(plan.pre || []);
await send("Page.navigate", { url });
await run(plan.steps || []);
fs.writeFileSync(path.join(out, "console.txt"), logs.join("\n") + "\n");
edge.kill();
await sleep(500);
ws.close();
process.exit(0);
