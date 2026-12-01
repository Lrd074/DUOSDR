import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const context = { window: {} };
vm.runInNewContext(fs.readFileSync(new URL("../content.js", import.meta.url), "utf8"), context);
const content = context.window.SDR_CONTENT;

test("catálogo público mantém as 13 unidades e os 39 títulos de atividade", () => {
  assert.equal(content.units.length, 13);
  assert.equal(content.units.reduce((n, u) => n + u.lessons.length, 0), 39);
  for (const unit of content.units) for (const lesson of unit.lessons) assert.ok(lesson.title);
});

test("conteúdo completo das lições não é enviado no catálogo público", () => {
  for (const unit of content.units) for (const lesson of unit.lessons) {
    assert.deepEqual(Object.keys(lesson), ["title"]);
  }
  const publicBundle = JSON.stringify(content.units);
  assert.doesNotMatch(publicBundle, /questions|choices|correct_index|workUse|sourceIds|explain|example/i);
  assert.doesNotMatch(publicBundle, /O que fazer ao errar uma questão/);
});

test("recursos iniciais e conhecimento da Everest têm cobertura mínima", () => {
  assert.ok(content.glossary.length >= 40);
  assert.ok(content.templates.length >= 15);
  assert.ok(content.objections.length >= 30);
  assert.equal(content.scenarios.length, 12);
  assert.equal(content.sources.filter(source => source.type === "institucional").length, 6);
  assert.ok(content.sources.length >= 25);
  assert.equal(content.services.length, 12);
  for (const service of content.services) {
    assert.ok(content.sources.some(source => source.url === service.source.url));
    assert.ok(service.caution.length > 15);
  }
});

test("as referências têm metadados e são associadas às aulas", () => {
  const ids = new Set(content.sources.map(source => source.id));
  for (const source of content.sources) {
    assert.ok(source.title && source.author && source.url && source.subject && source.supports);
    assert.match(source.checked, /^\d{4}-\d{2}-\d{2}$/);
    assert.ok(["oficial", "educacional", "especializada", "institucional"].includes(source.type));
    assert.ok(source.reviewCycle.length > 10);
  }
  assert.ok(ids.size >= 25, "fontes continuam disponíveis para as telas de aprendizagem");
});

test("migração protege o conteúdo e valida os pré-requisitos no banco", () => {
  const sql = fs.readFileSync(new URL("../supabase/migrations/20261201133200_secure_locked_lesson_content.sql", import.meta.url), "utf8");
  const hardenedSql = fs.readFileSync(new URL("../supabase/migrations/20261201140000_invoker_lesson_content.sql", import.meta.url), "utf8");
  const styles = fs.readFileSync(new URL("../app.css", import.meta.url), "utf8");
  assert.match(sql, /private\.lesson_content/);
  assert.match(sql, /private\.exercise_content/);
  assert.match(sql, /grant select \(id, module_id, sort_order, title\) on public\.lessons to anon, authenticated/i);
  assert.match(sql, /revoke all on table public\.exercises from public, anon, authenticated/i);
  assert.match(sql, /function public\.get_lesson_content/);
  assert.match(sql, /grant execute on function public\.get_lesson_content\(text\) to authenticated/i);
  assert.match(sql, /lesson prerequisite incomplete/);
  assert.match(hardenedSql, /security invoker/i);
  assert.doesNotMatch(hardenedSql, /security definer/i);
  assert.match(hardenedSql, /create policy "exercise content read unlocked"/i);
  assert.match(styles, /@media\(max-width:640px\).*unit-objective/);
  assert.match(styles, /locked-activity-button/);
});

test("seed público e servidor local não entregam arquivos SQL do backend", () => {
  const seed = fs.readFileSync(new URL("../supabase/seed.sql", import.meta.url), "utf8");
  const server = fs.readFileSync(new URL("../scripts/serve.mjs", import.meta.url), "utf8");
  assert.doesNotMatch(seed, /insert into public\.exercises/i);
  assert.doesNotMatch(seed, /No trabalho:|O que fazer ao errar uma questão/);
  assert.match(server, /pathname\.startsWith\("\/supabase\/"\)/);
});

test("fontes institucionais da Everest são verificáveis no domínio oficial", () => {
  const institutional = content.sources.filter(source => source.type === "institucional");
  for (const source of institutional) {
    assert.ok(source.url.startsWith("https://everestcontabilidade.com/"));
    assert.equal(source.checked, "2026-12-01");
  }
});
