import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const root = new URL("../", import.meta.url);
const appSource = fs.readFileSync(new URL("app.js", root), "utf8");
const contentSource = fs.readFileSync(new URL("content.js", root), "utf8");

function createApp({ pathname = "/login", hash = "", stored = null, respond = async () => ({ status: 200, body: [] }) } = {}) {
  const listeners = {};
  const calls = [];
  const app = { innerHTML: "" };
  const feedback = { textContent: "", className: "", hidden: true, setAttribute() {} };
  const location = { origin: "https://app.test", pathname, search: "", hash };
  const history = {
    pushState(_state, _title, path) { setPath(path); },
    replaceState(_state, _title, path) { setPath(path); }
  };
  function setPath(path) {
    const url = new URL(path, location.origin);
    location.pathname = url.pathname;
    location.search = url.search;
    location.hash = url.hash;
  }
  const localStorage = new Map(stored ? [["sdr-na-pratica-v1", JSON.stringify(stored)]] : []);
  const context = {
    window: { SUPABASE_CONFIG: { url: "https://project.test", publishableKey: "sb_publishable_test" }, location, history, addEventListener() {} },
    location, history,
    localStorage: { getItem(key) { return localStorage.get(key) ?? null; }, setItem(key, value) { localStorage.set(key, value); } },
    document: {
      title: "", body: { append() {} },
      getElementById(id) { return id === "app" ? app : null; },
      querySelector(selector) { return selector === "[data-auth-feedback]" ? feedback : null; },
      addEventListener(type, listener) { listeners[type] = listener; },
      createElement() { return { remove() {}, setAttribute() {} }; }
    },
    FormData: class { constructor(form) { this.values = form.values || {}; } get(key) { return this.values[key] ?? null; } },
    URLSearchParams, Date, Math, JSON, console: { info() {}, log() {}, error() {} },
    setTimeout, clearTimeout,
    fetch: async (url, options = {}) => {
      const call = { url: String(url), options };
      calls.push(call);
      const result = await respond(call);
      return { ok: (result.status ?? 200) >= 200 && (result.status ?? 200) < 300, status: result.status ?? 200, text: async () => JSON.stringify(result.body ?? null) };
    }
  };
  vm.runInNewContext(contentSource, context);
  vm.runInNewContext(appSource, context);
  return { app, calls, feedback, listeners, location, localStorage, context };
}

const settle = () => new Promise(resolve => setImmediate(resolve));
const submit = async (h, mode, values, valid = true) => {
  const button = { dataset: { idleLabel: "Continuar" }, querySelector: () => ({ textContent: "" }), setAttribute() {} };
  const form = { dataset: { authForm: mode }, values, isConnected: true, matches: selector => selector === "[data-auth-form]", checkValidity: () => valid, reportValidity() {}, querySelectorAll: () => [], querySelector: () => button };
  await h.listeners.submit({ target: form, preventDefault() {} });
  return form;
};
const clickLink = async (h, path) => h.listeners.click({ target: { closest(selector) { return selector === "[data-auth-nav]" ? { dataset: { authNav: path } } : null; } }, preventDefault() {} });

test("login e cadastro são rotas e páginas independentes com navegação própria", async () => {
  const login = createApp({ pathname: "/login" }); await settle();
  assert.match(login.app.innerHTML, /Que bom ter você de volta!/);
  assert.match(login.app.innerHTML, /data-auth-form="login"/);
  assert.doesNotMatch(login.app.innerHTML, /name="name"/);
  await clickLink(login, "/cadastro");
  assert.equal(login.location.pathname, "/cadastro");
  assert.match(login.app.innerHTML, /Vamos começar sua jornada!/);
  assert.match(login.app.innerHTML, /name="confirmation"/);
  await clickLink(login, "/login");
  assert.equal(login.location.pathname, "/login");
  assert.match(login.app.innerHTML, /Que bom ter você de volta!/);
});

test("rota principal redireciona visitante sem sessão para o login", async () => {
  const h = createApp({ pathname: "/" }); await settle();
  assert.equal(h.location.pathname, "/login");
  assert.match(h.app.innerHTML, /data-auth-form="login"/);
});

test("cadastro valida campos e segue o fluxo de confirmação de e-mail do Supabase", async () => {
  const h = createApp({ pathname: "/cadastro", respond: async ({ url }) => url.endsWith("/auth/v1/signup") ? { body: { user: { id: "user-1", email: "ana@example.com" }, session: null } } : { body: [] } });
  await settle();
  await submit(h, "signup", { name: "", email: "ana@example.com", password: "password1", confirmation: "password1" }, false);
  assert.equal(h.calls.length, 0, "dados inválidos não devem chamar o Supabase");
  await submit(h, "signup", { name: "Ana", email: "endereco-invalido", password: "password1", confirmation: "password1" });
  assert.equal(h.calls.length, 0, "e-mail inválido não deve chamar o Supabase");
  assert.match(h.feedback.textContent, /e-mail válido/i);
  await submit(h, "signup", { name: "Ana", email: "ana@example.com", password: "password1", confirmation: "different1" });
  assert.equal(h.calls.length, 0, "senhas diferentes não devem chamar o Supabase");
  await submit(h, "signup", { name: "Ana", email: "ana@example.com", password: "password1", confirmation: "password1" });
  assert.equal(h.calls.length, 1);
  assert.deepEqual(JSON.parse(h.calls[0].options.body), { email: "ana@example.com", password: "password1", data: { display_name: "Ana" } });
  assert.equal(h.location.pathname, "/login");
  assert.match(h.app.innerHTML, /confirmar o e-mail/i);
  assert.equal(h.localStorage.get("sdr-na-pratica-v1"), undefined, "cadastro pendente de confirmação não cria sessão local");
});

test("cadastro sem confirmação obrigatória inicia a sessão retornada pelo Supabase", async () => {
  const session = { access_token: "signup-access", refresh_token: "signup-refresh", expires_in: 3600, user: { id: "user-2", email: "bia@example.com", user_metadata: { display_name: "Bia" } } };
  const h = createApp({ pathname: "/cadastro", respond: async ({ url }) => url.endsWith("/auth/v1/signup") ? { body: session } : { body: [] } });
  await settle();
  await submit(h, "signup", { name: "Bia", email: "bia@example.com", password: "password2", confirmation: "password2" });
  assert.equal(h.location.pathname, "/");
  assert.match(h.app.innerHTML, /Seu progresso de hoje/);
  assert.equal(JSON.parse(h.localStorage.get("sdr-na-pratica-v1")).identity, "user-2");
});

test("login inválido mostra mensagem amigável e não registra a senha", async () => {
  const h = createApp({ respond: async ({ url }) => url.includes("grant_type=password") ? { status: 400, body: { code: "invalid_credentials", message: "Invalid login credentials" } } : { body: [] } });
  await settle();
  await submit(h, "login", { email: "ana@example.com", password: "senha-secreta" });
  assert.match(h.feedback.textContent, /E-mail ou senha incorretos/);
  assert.doesNotMatch(h.feedback.textContent, /invalid_credentials|Supabase|senha-secreta/i);
  assert.equal(h.calls.length, 1);
  assert.equal(h.calls[0].options.headers.Authorization, undefined);
  assert.equal(h.location.pathname, "/login");
});

test("login válido persiste sessão, carrega o progresso e o logout volta à rota protegida", async () => {
  const session = { access_token: "access-1", refresh_token: "refresh-1", expires_in: 3600, user: { id: "user-1", email: "ana@example.com", user_metadata: { display_name: "Ana" } } };
  const h = createApp({ respond: async ({ url }) => url.includes("grant_type=password") ? { body: session } : { body: [] } });
  await settle();
  await submit(h, "login", { email: "ana@example.com", password: "password1" });
  assert.equal(h.location.pathname, "/");
  assert.match(h.app.innerHTML, /Seu progresso de hoje/);
  assert.equal(JSON.parse(h.localStorage.get("sdr-na-pratica-v1")).session.access_token, "access-1");
  const action = { dataset: { action: "logout" } };
  await h.listeners.click({ target: { closest(selector) { return selector === "[data-action]" ? action : null; } } });
  assert.equal(h.location.pathname, "/login");
  assert.match(h.app.innerHTML, /Que bom ter você de volta!/);
});

test("recuperação usa endpoint oficial e não revela se o e-mail existe", async () => {
  const h = createApp({ pathname: "/recuperar-senha", respond: async () => ({ body: {} }) });
  await settle();
  await submit(h, "recover", { email: "ana@example.com" });
  assert.equal(h.calls.length, 1);
  assert.match(h.calls[0].url, /\/auth\/v1\/recover$/);
  assert.equal(JSON.parse(h.calls[0].options.body).email, "ana@example.com");
  assert.match(h.feedback.textContent, /Se o endereço estiver cadastrado/);
  assert.doesNotMatch(h.feedback.textContent, /ana@example.com|cadastrado com sucesso/i);
});

test("link de recuperação aceita nova senha e não persiste o token temporário", async () => {
  const h = createApp({ hash: "#access_token=recovery-access&refresh_token=recovery-refresh&type=recovery", respond: async () => ({ body: { id: "user-1" } }) });
  await settle();
  assert.equal(h.location.pathname, "/redefinir-senha");
  assert.match(h.app.innerHTML, /data-auth-form="reset"/);
  await submit(h, "reset", { password: "nova-senha-123", confirmation: "nova-senha-123" });
  const update = h.calls.find(call => call.url.endsWith("/auth/v1/user"));
  assert.equal(update.options.method, "PUT");
  assert.equal(update.options.headers.Authorization, "Bearer recovery-access");
  assert.equal(h.location.pathname, "/login");
  assert.match(h.app.innerHTML, /Senha atualizada/);
  assert.doesNotMatch(h.localStorage.get("sdr-na-pratica-v1") || "", /recovery-access|nova-senha-123/);
});

test("sessão válida é restaurada e sessão expirada renova pelo refresh token", async () => {
  const stored = { name: "Ana", email: "ana@example.com", identity: "user-1", xp: 75, done: { "u00-l00": true }, session: { access_token: "old-access", refresh_token: "old-refresh", expires_at: Math.floor(Date.now() / 1000) - 10, user: { id: "user-1", email: "ana@example.com" } } };
  const h = createApp({ pathname: "/", stored, respond: async ({ url }) => url.includes("grant_type=refresh_token") ? { body: { access_token: "new-access", refresh_token: "new-refresh", expires_in: 3600, user: { id: "user-1", email: "ana@example.com" } } } : { body: [] } });
  await settle(); await settle();
  assert.equal(h.location.pathname, "/");
  assert.match(h.app.innerHTML, /Seu progresso de hoje/);
  const saved = JSON.parse(h.localStorage.get("sdr-na-pratica-v1"));
  assert.equal(saved.session.access_token, "new-access");
  assert.equal(saved.xp, 75);
  assert.equal(saved.done["u00-l00"], true, "o identificador de progresso original é preservado");
});
