import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";

const migration = fs.readFileSync(new URL("../supabase/migrations/20261201150000_administrative_rbac.sql", import.meta.url), "utf8");
const hardening = fs.readFileSync(new URL("../supabase/migrations/20261201152000_harden_admin_rpc_exposure.sql", import.meta.url), "utf8");
const aiAudit = fs.readFileSync(new URL("../supabase/migrations/20261201153000_audit_ai_configuration.sql", import.meta.url), "utf8");
const integration = fs.readFileSync(new URL("../supabase/tests/admin_rbac.sql", import.meta.url), "utf8");
const readme = fs.readFileSync(new URL("../README.md", import.meta.url), "utf8");

test("RBAC amplia a tabela de papéis existente sem criar outra fonte de autoridade", () => {
  assert.match(migration, /alter table public\.user_roles/);
  assert.match(migration, /'STUDENT', 'ADMIN', 'DEV', 'OWNER'/);
  assert.match(migration, /revoke insert, update, delete, truncate, references, trigger on public\.user_roles/);
  assert.match(migration, /values\(new\.id, 'STUDENT'\)/);
});

test("permissões e concessões usam RLS e associações verificadas do Supabase Auth", () => {
  assert.match(migration, /create table public\.user_permissions/);
  assert.match(migration, /create table public\.access_grants/);
  assert.match(migration, /email_confirmed_at is not null/);
  assert.match(migration, /on_auth_user_confirmed_attach_grants/);
  assert.match(migration, /create table public\.admin_audit_logs/);
  assert.match(migration, /create table public\.admin_settings/);
  assert.match(migration, /Edge Function secrets/);
  assert.match(migration, /security invoker/i);
  assert.match(hardening, /alter function public\.admin_grant_access[\s\S]*set schema private/i);
  assert.match(hardening, /create function public\.admin_grant_access[\s\S]*security invoker/i);
  assert.match(hardening, /administrators read access grants/);
  assert.match(aiAudit, /'ai\.config_changed'/);
  assert.doesNotMatch(aiAudit, /p_value\s*\)\s*\);\s*$/);
});

test("módulo excepcional não ignora sequência das lições e o XP valida a mesma autorização", () => {
  assert.match(migration, /private\.module_unlocked/);
  assert.match(migration, /private\.lesson_unlocked/);
  assert.match(migration, /if not private\.has_permission\('module_access', v_module\)/);
  assert.match(migration, /previous lesson is incomplete/);
  assert.match(integration, /if private\.lesson_unlocked\(v_second\) then raise exception 'module exception skipped lesson order'/);
});

test("testes de integração cobrem STUDENT, ADMIN, DEV, concessão pendente e revogação", () => {
  for (const expected of ["student gained privileged role", "admin read developer settings", "admin promoted a user to DEV", "verified pending grant did not attach", "developer promoted a user to OWNER", "revoked grant still authorizes", "expired permission still authorizes", "module grant fabricated progress"]) {
    assert.ok(integration.includes(expected), `missing scenario: ${expected}`);
  }
  assert.match(integration, /rollback;/i);
});

test("bootstrap do OWNER é documentado fora do cadastro e da API pública", () => {
  assert.match(readme, /primeiro `OWNER` deve usar a ferramenta local `scripts\/bootstrap-owner\.ts`/i);
  assert.match(readme, /npm run bootstrap:owner/);
  assert.match(readme, /exige e-mail confirmado/i);
  assert.match(migration, /v_role not in \('STUDENT','ADMIN','DEV'\)/);
});

