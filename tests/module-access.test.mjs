import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const root = new URL("../", import.meta.url);
const appSource = fs.readFileSync(new URL("app.js", root), "utf8");
const contentSource = fs.readFileSync(new URL("content.js", root), "utf8");
const questions = [0, 1, 2].map(n => ({ id: `u00-l00-q${n}`, prompt: `Pergunta liberada ${n}`, choices: ["A", "B"], answer: 0, why: "Explicação liberada após validar os pré-requisitos." }));

function createApp({ done = {}, pathname = "/", rpcStatus = 200 } = {}) {
  const listeners = {}, calls = [], app = { innerHTML: "" }, storage = new Map();
  const location = { origin: "https://app.test", pathname, search: "", hash: "" };
  const state = { identity: "student-1", name: "Ana", email: "ana@example.com", session: { access_token: "session-test", refresh_token: "refresh-test", expires_at: Math.floor(Date.now() / 1000) + 3600 }, done, xp: 50, streak: 2, wrong: [], achievements: [], simulations: [] };
  storage.set("sdr-na-pratica-v1", JSON.stringify(state));
  const history = { pushState(_s, _t, path) { location.pathname = new URL(path, location.origin).pathname; }, replaceState(_s, _t, path) { location.pathname = new URL(path, location.origin).pathname; } };
  const context = {
    window: { SUPABASE_CONFIG: { url: "https://project.test", publishableKey: "sb_publishable_test" }, location, history, addEventListener() {} },
    location, history,
    localStorage: { getItem(key) { return storage.get(key) ?? null; }, setItem(key, value) { storage.set(key, value); } },
    document: { title: "", body: { append() {} }, getElementById(id) { return id === "app" ? app : null; }, querySelector() { return null; }, addEventListener(type, listener) { listeners[type] = listener; }, createElement() { return { remove() {}, setAttribute() {} }; } },
    FormData: class {}, URLSearchParams, Date, Math, JSON, console: { info() {}, log() {}, error() {} }, setTimeout, clearTimeout,
    fetch: async (url, options = {}) => {
      calls.push({ url: String(url), options });
      if (String(url).includes("/rpc/get_lesson_content")) return { ok: rpcStatus >= 200 && rpcStatus < 300, status: rpcStatus, text: async () => JSON.stringify(rpcStatus === 200 ? { id: "u01-l01", title: "Seu ponto de partida", explain: "Conteúdo que só chega após autorização.", example: "Exemplo protegido", workUse: "Uso protegido", sourceIds: [], questions } : { message: "lesson prerequisite incomplete" }) };
      return { ok: true, status: 200, text: async () => "[]" };
    }
  };
  vm.runInNewContext(contentSource, context);
  vm.runInNewContext(appSource, context);
  return { app, calls, listeners, storage, location };
}

const settle = () => new Promise(resolve => setTimeout(resolve, 0));
async function clickAction(h, action) {
  await h.listeners.click({ target: { closest(selector) { return selector === "[data-action]" ? { dataset: { action } } : null; } } });
}
const completedFirstUnit = () => Object.fromEntries([0, 1, 2].map(i => [`u00-l0${i}`, true]));

test("módulos bloqueados abrem o programa, mas suas atividades continuam sem conteúdo", async () => {
  const h = createApp(); await settle();
  await clickAction(h, "unit-3");
  assert.match(h.app.innerHTML, /Contabilidade sem mistério/);
  assert.match(h.app.innerHTML, /🔒/);
  assert.match(h.app.innerHTML, /pré-requisito/i);
  assert.match(h.app.innerHTML, /locked-activity/);
  await clickAction(h, "lesson-3-0");
  assert.equal(h.calls.some(call => call.url.includes("get_lesson_content")), false);
  assert.doesNotMatch(h.app.innerHTML, /DESAFIO 1 DE/);
});

test("módulo disponível carrega uma lição pelo RPC protegido do Supabase", async () => {
  const h = createApp({ done: completedFirstUnit() }); await settle();
  await clickAction(h, "unit-1");
  assert.match(h.app.innerHTML, /ATIVIDADE 01/);
  assert.match(h.app.innerHTML, /Começar/);
  await clickAction(h, "lesson-1-0");
  assert.equal(h.calls.filter(call => call.url.includes("get_lesson_content")).length, 1);
  assert.match(h.app.innerHTML, /Conteúdo que só chega após autorização/);
  assert.match(h.app.innerHTML, /Pergunta liberada 0/);
});

test("resposta de bloqueio do backend não abre a lição nem soma XP", async () => {
  const h = createApp({ done: completedFirstUnit(), rpcStatus: 403 }); await settle();
  await clickAction(h, "unit-1");
  const before = JSON.parse(h.storage.get("sdr-na-pratica-v1")).xp;
  await clickAction(h, "lesson-1-0");
  assert.doesNotMatch(h.app.innerHTML, /Pergunta liberada/);
  assert.equal(JSON.parse(h.storage.get("sdr-na-pratica-v1")).xp, before);
});

test("unidade concluída mantém estado de 100% e permite revisar lições", async () => {
  const done = { ...completedFirstUnit() };
  const h = createApp({ done }); await settle();
  await clickAction(h, "unit-0");
  assert.match(h.app.innerHTML, /100%/);
  assert.match(h.app.innerHTML, /Concluída · revisar/);
  await clickAction(h, "lesson-0-0");
  assert.ok(h.calls.some(call => call.url.includes("get_lesson_content")), "a revisão usa a mesma validação de conteúdo do backend");
});

test("estado de progresso permanece no armazenamento após recarregar a aplicação", async () => {
  const h = createApp({ done: completedFirstUnit() }); await settle();
  const saved = JSON.parse(h.storage.get("sdr-na-pratica-v1"));
  const reloaded = createApp({ done: saved.done }); await settle();
  await clickAction(reloaded, "unit-1");
  assert.match(reloaded.app.innerHTML, /Disponível/);
});

test("rota direta não expõe a tela nem os exercícios de uma atividade", async () => {
  const h = createApp({ pathname: "/aula/u03-l01" }); await settle();
  assert.doesNotMatch(h.app.innerHTML, /Pergunta liberada|Conteúdo que só chega após autorização/);
  assert.equal(h.calls.some(call => call.url.includes("get_lesson_content")), false);
});
