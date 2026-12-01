import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import { runBootstrap } from "../scripts/bootstrap-owner.ts";

const cwd = new URL("../", import.meta.url).pathname;
const env = { SUPABASE_URL: "https://demo.supabase.co", SUPABASE_SECRET_KEY: "test-secret-never-log" };
const json = (value, status = 200) => new Response(JSON.stringify(value), { status, headers: { "content-type": "application/json" } });

function fakeSupabase({ users = [], owners = [], onInsert } = {}) {
  const calls = [];
  const fetchImpl = async (input, init = {}) => {
    const url = new URL(String(input));
    calls.push({ url: url.toString(), method: init.method || "GET", headers: init.headers, body: init.body });
    if (url.pathname === "/auth/v1/admin/users") return json({ users });
    if (url.pathname === "/rest/v1/user_roles" && init.method === "POST") {
      onInsert?.(JSON.parse(init.body));
      return new Response(null, { status: 201 });
    }
    if (url.pathname === "/rest/v1/user_roles") return json(owners);
    throw new Error("unexpected request");
  };
  return { calls, fetchImpl };
}

test("recusa e-mail inexistente sem tentar gravar papel", async () => {
  const mock = fakeSupabase();
  await assert.rejects(runBootstrap({ args: ["--email", "none@example.com"], env, cwd, fetchImpl: mock.fetchImpl }), /Nenhuma conta existente/);
  assert.equal(mock.calls.some((call) => call.method === "POST"), false);
});

test("recusa conta com e-mail ainda não confirmado", async () => {
  const mock = fakeSupabase({ users: [{ id: "student-1", email: "ana@example.com", email_confirmed_at: null }] });
  await assert.rejects(runBootstrap({ args: ["--email", "ana@example.com"], env, cwd, fetchImpl: mock.fetchImpl }), /ainda não foi confirmado/);
  assert.equal(mock.calls.some((call) => call.url.includes("user_roles")), false);
});

test("promove apenas a conta existente verificada, normaliza o e-mail e não imprime credenciais", async () => {
  let inserted;
  const mock = fakeSupabase({ users: [{ id: "student-1", email: "ana@example.com", email_confirmed_at: "2026-12-01T10:00:00Z" }], onInsert: (row) => { inserted = row; } });
  const messages = [];
  const result = await runBootstrap({ args: ["--email", " ANA@EXAMPLE.COM "], env, cwd, fetchImpl: mock.fetchImpl, write: (message) => messages.push(message) });
  assert.equal(result, "created");
  assert.deepEqual(inserted, { user_id: "student-1", role: "OWNER" });
  assert.match(mock.calls[0].url, /auth\/v1\/admin\/users/);
  assert.equal(mock.calls.at(-1).headers.Authorization, `Bearer ${env.SUPABASE_SECRET_KEY}`);
  assert.doesNotMatch(messages.join("\n"), /test-secret-never-log/);
});

test("recusa outro OWNER e é idempotente para a mesma conta", async () => {
  const account = { id: "student-1", email: "ana@example.com", email_confirmed_at: "confirmed" };
  const other = fakeSupabase({ users: [account], owners: [{ user_id: "owner-2" }] });
  await assert.rejects(runBootstrap({ args: ["--email", "ana@example.com"], env, cwd, fetchImpl: other.fetchImpl }), /Já existe outro OWNER/);
  assert.equal(other.calls.some((call) => call.method === "POST"), false);

  const same = fakeSupabase({ users: [account], owners: [{ user_id: "student-1" }] });
  assert.equal(await runBootstrap({ args: ["--email", "ana@example.com"], env, cwd, fetchImpl: same.fetchImpl }), "already-owner");
  assert.equal(same.calls.some((call) => call.method === "POST"), false);
});

test("um conflito concorrente no índice único não cria um segundo OWNER", async () => {
  let roleReads = 0;
  let posts = 0;
  const fetchImpl = async (input, init = {}) => {
    const url = new URL(String(input));
    if (url.pathname === "/auth/v1/admin/users") return json({ users: [{ id: "student-1", email: "ana@example.com", email_confirmed_at: "confirmed" }] });
    if (url.pathname === "/rest/v1/user_roles" && init.method === "POST") { posts += 1; return json({ message: "conflict" }, 409); }
    if (url.pathname === "/rest/v1/user_roles") { roleReads += 1; return json(roleReads === 1 ? [] : [{ user_id: "student-1" }]); }
    throw new Error("unexpected request");
  };
  assert.equal(await runBootstrap({ args: ["--email", "ana@example.com"], env, cwd, fetchImpl }), "already-owner");
  assert.equal(posts, 1);
});

test("exige credenciais e confirma que .env.local é ignorado pelo Git", async () => {
  let calls = 0;
  await assert.rejects(runBootstrap({ args: ["--email", "ana@example.com"], env: {}, cwd: "/missing-local-config", fetchImpl: async () => { calls += 1; throw new Error("unexpected"); } }), /Configure SUPABASE_URL/);
  assert.equal(calls, 0);
  assert.match(fs.readFileSync(new URL("../.gitignore", import.meta.url), "utf8"), /^\.env\.\*$/m);
  assert.match(fs.readFileSync(new URL("../package.json", import.meta.url), "utf8"), /bootstrap:owner/);
});

test("migration garante somente um OWNER e audita bootstrap local como evento de sistema", () => {
  const migration = fs.readFileSync(new URL("../supabase/migrations/20261201154000_secure_first_owner_bootstrap.sql", import.meta.url), "utf8");
  assert.match(migration, /unique index user_roles_only_one_owner_idx/);
  assert.match(migration, /'trusted_local_bootstrap'/);
  assert.match(migration, /'system', 'trusted_local_bootstrap', 'role\.changed'/);
});

