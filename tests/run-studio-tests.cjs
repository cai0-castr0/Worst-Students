// Executa testes multiplayer no Studio aberto, sem publicar a experiência.
const { spawn } = require("node:child_process");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const readline = require("node:readline");

const scenarios = { round: 2, round3: 3, task: 2, task2: 2, chair: 2, board: 2, hud: 2, click: 2, button: 2, catch: 2, leave: 2, marathon: 2, random: 2, rate: 2, warning: 2, settings: 2, join: 2, media: 2, rooms: 3, roomqueue: 4, botstudents: 1, botteacher: 1, entrance: 2, spectate: 3, ambient: 1, abilities: 3, abilityui: 2, botlab: 1, botcafe: 1, botescola: 1, vote: 2, minigamewrong: 2, minigamefast: 2, minigameui: 2, minigamemirar: 2, minigamememoria: 2, minigameritmo: 2, minigameequilibrio: 2, hide: 2, events: 2, fases: 1, gym: 2, zones: 2, note: 3, progress: 2, shopui: 1 };
const selected = process.argv.slice(2);
const names = selected.length ? selected : Object.keys(scenarios);
if (names.some((name) => !Object.hasOwn(scenarios, name))) {
  console.error(`Cenários: ${Object.keys(scenarios).join(", ")}`);
  process.exit(1);
}
const serverSource = readFileSync(join(__dirname, "studio-phase1.server.luau"), "utf8");
const clientSource = readFileSync(join(__dirname, "studio-phase1.client.luau"), "utf8");
if (serverSource.includes("]==]") || clientSource.includes("]==]")) throw Error("Delimitador inválido no teste");
const proc = spawn("cmd.exe", ["/c", "%LOCALAPPDATA%\\Roblox\\mcp.bat"], {
  stdio: ["pipe", "pipe", "pipe"], windowsHide: true,
});
const lines = readline.createInterface({ input: proc.stdout });
const pending = new Map();
let next = 0;
let stderr = "";
proc.stderr.on("data", (data) => { stderr += data.toString(); });
lines.on("line", (line) => {
  try {
    const message = JSON.parse(line);
    if (pending.has(message.id)) {
      pending.get(message.id)(message);
      pending.delete(message.id);
    }
  } catch { /* ignora saída que não é JSON-RPC */ }
});
function request(method, params) {
  return new Promise((resolve, reject) => {
    const id = ++next;
    const timeout = setTimeout(() => { pending.delete(id); reject(Error(`Tempo esgotado: ${method}`)); }, 90000);
    pending.set(id, (value) => { clearTimeout(timeout); resolve(value); });
    proc.stdin.write(JSON.stringify({ jsonrpc: "2.0", id, method, params }) + "\n");
  });
}
function content(response) {
  if (response.error) throw Error(JSON.stringify(response.error));
  if (response.result?.isError) throw Error(response.result.content?.map((x) => x.text).join(" "));
  return response.result.content?.filter((x) => x.type === "text").map((x) => x.text).join(" ") || "";
}
async function call(name, args = {}) { return content(await request("tools/call", { name, arguments: args })); }
(async () => {
  let studioId;
  let installed = false;
  try {
    await request("initialize", { protocolVersion: "2024-11-05", capabilities: {}, clientInfo: { name: "worst-students-tests", version: "1" } });
    proc.stdin.write(JSON.stringify({ jsonrpc: "2.0", method: "notifications/initialized" }) + "\n");
    const studios = JSON.parse(await call("list_roblox_studios")).studios.filter((studio) => studio.responsive !== false);
    if (studios.length !== 1 || studios[0].mode !== "Edit") throw Error("Abra apenas um Studio com o mapa em modo de edição.");
    studioId = studios[0].id;
    const setup = `local serverParent=game:GetService("ServerScriptService"); local clientParent=game:GetService("StarterPlayer").StarterPlayerScripts
assert(not serverParent:FindFirstChild("WorstStudentsTemporaryTest") and not clientParent:FindFirstChild("WorstStudentsTemporaryClient"), "Já existem scripts temporários com esses nomes")
local server=Instance.new("Script"); server.Name="WorstStudentsTemporaryTest"; server.Source=[==[${serverSource}]==]; server.Parent=serverParent
local client=Instance.new("LocalScript"); client.Name="WorstStudentsTemporaryClient"; client.Source=[==[${clientSource}]==]; client.Parent=clientParent; return "OK"`;
    await call("execute_luau", { studio_id: studioId, datamodel_type: "Edit", code: setup });
    installed = true;
    for (const name of names) {
      const code = `return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(${scenarios[name]}, "WorstStudents:${name}")`;
      const result = await call("execute_luau", { studio_id: studioId, datamodel_type: "Edit", code, timeout: 120 });
      console.log(result);
      if (!result.startsWith("PASS:")) throw Error(`Teste ${name} falhou`);
    }
  } finally {
    if (installed && studioId) {
      const cleanup = `for _, parent in {game:GetService("ServerScriptService"), game:GetService("StarterPlayer").StarterPlayerScripts} do for _, name in {"WorstStudentsTemporaryTest", "WorstStudentsTemporaryClient"} do local s=parent:FindFirstChild(name); if s then s:Destroy() end end end; return "OK"`;
      try { await call("execute_luau", { studio_id: studioId, datamodel_type: "Edit", code: cleanup }); }
      catch (error) { console.error("Remova os scripts temporários no Studio:", error.message); }
    }
    proc.kill();
  }
})().catch((error) => { console.error(error.message, stderr); process.exitCode = 1; });
