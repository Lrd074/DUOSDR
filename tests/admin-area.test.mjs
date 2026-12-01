import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const root = new URL("../", import.meta.url);
const appSource = fs.readFileSync(new URL("app.js", root), "utf8");
const contentSource = fs.readFileSync(new URL("content.js", root), "utf8");

function createApp({ pathname = "/admin", session = true, admin = false } = {}) {
  const listeners = {}, calls = [], app = { innerHTML: "" };
  const location = { origin: "https://app.test", pathname, search: "", hash: "" };
  const history = {
    pushState(_s, _t, path) { location.pathname = new URL(path, location.origin).pathname; },
    replaceState(_s, _t, path) { location.pathname = new URL(path, location.origin).pathname; }
  };
  const stored = session ? { identity: "user-1", name: "Ana", email: "ana@example.com", session: { access_token: "session-test", refresh_token: "refresh-test", expires_at: Math.floor(Date.now() / 1000) + 3600 }, done: {}, xp: 0, settings: {}, achievements: [] } : null;
  const data = new Map(stored ? [["sdr-na-pratica-v1", JSON.stringify(stored)]] : []);
  const context = {
    window: { SUPABASE_CONFIG: { url: "https://project.test", publishableKey: "sb_publishable_test" }, location, history, addEventListener() {} },
    location, history,
    localStorage: { getItem(k) { return data.get(k) ?? null; }, setItem(k, v) { data.set(k, v); } },
    document: { title: "", body: { append() {} }, getElementById(id) { return id === "app" ? app : null; }, querySelector() { return null; }, addEventListener(type, fn) { listeners[type] = fn; }, createElement() { return { remove() {}, setAttribute() {} }; } },
    FormData: class { constructor(form) { this.values = form.values || {}; } get(key) { return this.values[key] ?? null; } },
    URLSearchParams, Date, Math, JSON, console: { info() {}, log() {}, error() {} }, setTimeout, clearTimeout,
    fetch: async (url, options = {}) => {
      const call = { url: String(url), options }; calls.push(call);
      let body = [];
      if (String(url).endsWith("/rpc/admin_access_context")) body = { admin_access: admin, owner: admin, content_edit: admin, content_publish: admin };
      if (String(url).endsWith("/rpc/admin_dashboard_summary")) body = { total_users: 2, active_users_30d: 1, users_with_ai: 0, pending_grants: 0, published_modules: 1, draft_modules: 0, ai_enabled: false, recent_activity: [] };
      if (String(url).endsWith("/rpc/admin_list_users")) body = { items: [], total: 0 };
      if (String(url).endsWith("/rpc/admin_list_modules")) body = [];
      return { ok: true, status: 200, text: async () => JSON.stringify(body) };
    }
  };
  vm.runInNewContext(contentSource, context);
  vm.runInNewContext(appSource, context);
  return { app, calls, location, listeners };
}
const settle = () => new Promise(resolve => setImmediate(resolve));

test("/admin redireciona visitantes sem sessão para o login", async () => {
  const h = createApp({ session: false }); await settle();
  assert.equal(h.location.pathname, "/login");
  assert.match(h.app.innerHTML, /ENTRAR NA CONTA/);
  assert.equal(h.calls.some(c => c.url.includes("admin_")), false);
});

test("STUDENT não carrega os dados administrativos do painel", async () => {
  const h = createApp({ admin: false }); await settle();
  assert.equal(h.location.pathname, "/");
  assert.equal(h.calls.filter(c => /rpc\/(admin_dashboard_summary|admin_list_users|admin_list_modules)/.test(c.url)).length, 0);
  assert.doesNotMatch(h.app.innerHTML, /Área administrativa|Visão geral/);
});

test("OWNER ou ADMIN autorizado carrega o dashboard real pelo Supabase", async () => {
  const h = createApp({ admin: true }); await settle();
  assert.equal(h.location.pathname, "/admin");
  assert.match(h.app.innerHTML, /Visão geral/);
  assert.match(h.app.innerHTML, /Usuários cadastrados/);
  assert.ok(h.calls.some(c => c.url.endsWith("/rpc/admin_access_context")));
  assert.ok(h.calls.some(c => c.url.endsWith("/rpc/admin_dashboard_summary")));
  assert.ok(h.calls.some(c => c.url.endsWith("/rpc/admin_list_users")));
});

test("migration da Área ADM mantém RPCs protegidos e não permite editar OWNER no painel", () => {
  const migration = fs.readFileSync(new URL("../supabase/migrations/20261201160000_admin_area.sql", import.meta.url), "utf8");
  const guard = fs.readFileSync(new URL("../supabase/migrations/20261201161000_admin_owner_role_guard.sql", import.meta.url), "utf8");
  assert.match(migration, /perform private\.admin_require_access\(\)/i);
  assert.match(migration, /create table public\.content_revisions/i);
  assert.match(migration, /create or replace function private\.admin_publish_content/i);
  assert.match(migration, /institutional source review required/i);
  assert.match(migration, /user_can_use_ai_training/i);
  assert.match(guard, /owner roles are managed outside the panel/i);
  assert.match(guard, /v_role not in \('STUDENT','ADMIN','DEV'\)/i);
});

test("servidor local entrega o index para a rota protegida /admin", () => {
  const server = fs.readFileSync(new URL("../scripts/serve.mjs", import.meta.url), "utf8");
  assert.match(server, /appRoutes\s*=\s*new Set\(\[[^\]]*"\/admin"/);
});
