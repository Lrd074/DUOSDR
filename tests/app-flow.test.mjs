import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

test("modo local continua útil para explorar a plataforma, sem liberar lições nem XP", async () => {
  const listeners = {}, app = { innerHTML: "" }, values = { "login-name": { value: "Ana" }, "login-email": { value: "" }, "login-pass": { value: "" } };
  const location = { pathname: "/login", search: "", hash: "" };
  const context = {
    window: { SUPABASE_CONFIG: { url: "", publishableKey: "" }, location, history: { pushState(_s, _t, path) { location.pathname = path; }, replaceState(_s, _t, path) { location.pathname = path; } }, addEventListener() {} },
    localStorage: { data: new Map(), getItem(k) { return this.data.get(k) ?? null; }, setItem(k, v) { this.data.set(k, v); } },
    document: { title: "", body: { append() {} }, getElementById(id) { return id === "app" ? app : values[id]; }, addEventListener(type, fn) { listeners[type] = fn; }, querySelector() { return null; }, createElement() { return { remove() {}, setAttribute() {} }; } },
    FormData: class { constructor(form) { this.form = form; } get(key) { return key === "message" ? this.form.message : null; } },
    navigator: {}, console: { info() {}, log() {}, error() {} }, setTimeout, clearTimeout
  };
  vm.runInNewContext(fs.readFileSync(new URL("../content.js", import.meta.url), "utf8"), context);
  vm.runInNewContext(fs.readFileSync(new URL("../app.js", import.meta.url), "utf8"), context);
  await new Promise(resolve => setImmediate(resolve));
  assert.match(app.innerHTML, /Que bom ter você de volta/);
  const click = async (action) => listeners.click({ target: { closest: selector => selector === "[data-action]" ? { dataset: { action } } : null } });
  await click("demo");
  assert.match(app.innerHTML, /Seu progresso de hoje/);
  await click("next");
  assert.doesNotMatch(app.innerHTML, /DESAFIO 1 DE/);
  assert.doesNotMatch(app.innerHTML, /25 XP/);
  const state = JSON.parse(context.localStorage.data.get("sdr-na-pratica-v1"));
  assert.equal(state.xp, 0);
  assert.deepEqual(state.done, {});
  await listeners.click({ target: { closest: selector => selector === "[data-page]" ? { dataset: { page: "simular" } } : null } });
  await click("sim-0");
  for (const message of ["Entendo. Como vocês organizam isso hoje?", "O que é mais difícil no processo?", "Podemos marcar uma conversa com a equipe?"]) {
    listeners.submit({ target: { message, matches: selector => selector === "[data-chat-form]" }, preventDefault() {} });
  }
  await click("end-sim");
  assert.match(app.innerHTML, /PONTUAÇÃO DE TREINO/);
});
