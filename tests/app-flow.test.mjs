import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

test("modo local permite entrar, responder três questões e salvar XP", async () => {
  const listeners = {};
  const values = { "login-name": { value: "Ana" }, "login-email": { value: "" }, "login-pass": { value: "" } };
  const app = { innerHTML: "" };
  const context = {
    window: { SUPABASE_CONFIG: { url: "", publishableKey: "" }, location: { pathname: "/login", search: "", hash: "" }, history: { pushState(_state, _title, path) { this.path = path; }, replaceState(_state, _title, path) { this.path = path; } }, addEventListener() {} },
    localStorage: { data: new Map(), getItem(k) { return this.data.get(k) ?? null; }, setItem(k, v) { this.data.set(k, v); } },
    document: {
      title: "", body: { append() {} },
      getElementById(id) { return id === "app" ? app : values[id]; },
      addEventListener(type, fn) { listeners[type] = fn; }, querySelector() { return null; },
      createElement() { return { remove() {}, setAttribute() {} }; }
    },
    FormData: class { constructor(form) { this.form = form; } get(key) { return key === "message" ? this.form.message : null; } },
    navigator: {}, console, setTimeout, clearTimeout
  };
  vm.runInNewContext(fs.readFileSync(new URL("../content.js", import.meta.url), "utf8"), context);
  vm.runInNewContext(fs.readFileSync(new URL("../app.js", import.meta.url), "utf8"), context);
  await new Promise(resolve => setImmediate(resolve));
  assert.match(app.innerHTML, /Que bom ter você de volta/);
  const click = async (attrs) => listeners.click({ target: { closest: (selector) => attrs[selector] || null } });
  await click({ "[data-action]": { dataset: { action: "demo" } } });
  assert.match(app.innerHTML, /Seu progresso de hoje/);
  await click({ "[data-action]": { dataset: { action: "next" } } });
  assert.match(app.innerHTML, /Seu ponto de partida/);
  for (const answer of [1, 1, 1]) {
    await click({ "[data-choice]": { dataset: { choice: String(answer) } } });
    assert.match(app.innerHTML, /Muito bem!/);
    await click({ "[data-action]": { dataset: { action: "advance" } } });
  }
  assert.match(app.innerHTML, /25 XP/);
  assert.match(app.innerHTML, /Concluída/);
  await click({ "[data-page]": { dataset: { page: "simular" } } });
  await click({ "[data-action]": { dataset: { action: "sim-0" } } });
  for (const message of ["Entendo. Como vocês organizam isso hoje?", "O que é mais difícil no processo?", "Podemos marcar uma conversa com a equipe?"]) {
    listeners.submit({ target: { message, matches: selector => selector === "[data-chat-form]" }, preventDefault() {} });
  }
  await click({ "[data-action]": { dataset: { action: "end-sim" } } });
  assert.match(app.innerHTML, /PONTUAÇÃO DE TREINO/);
});
