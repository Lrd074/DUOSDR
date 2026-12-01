import test from "node:test";
import assert from "node:assert/strict";
import fs from "node:fs";
import vm from "node:vm";

const context = { window: {} };
vm.runInNewContext(fs.readFileSync(new URL("../content.js", import.meta.url), "utf8"), context);
const content = context.window.SDR_CONTENT;

test("currículo tem 13 unidades, 39 lições e 117 exercícios", () => {
  assert.equal(content.units.length, 13);
  assert.equal(content.units.reduce((n, u) => n + u.lessons.length, 0), 39);
  assert.equal(content.units.reduce((n, u) => n + u.lessons.reduce((m, l) => m + l.questions.length, 0), 0), 117);
});

test("cada exercício tem alternativas, resposta válida e explicação", () => {
  for (const unit of content.units) for (const lesson of unit.lessons) {
    assert.equal(lesson.questions.length, 3, `${unit.title}: ${lesson.title}`);
    assert.equal(new Set(lesson.questions.map(q => q.prompt)).size, 3);
    for (const q of lesson.questions) {
      assert.ok(q.choices.length >= 2);
      assert.ok(q.answer >= 0 && q.answer < q.choices.length);
      assert.ok(q.why.length > 20);
    }
  }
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
  for (const unit of content.units) for (const lesson of unit.lessons) {
    assert.ok(lesson.workUse.length > 20, `${lesson.title}: exemplo de uso no trabalho`);
    assert.ok(lesson.sourceIds.length > 0, `${lesson.title}: referências associadas`);
    for (const id of lesson.sourceIds) assert.ok(ids.has(id), `${lesson.title}: fonte ${id} inexistente`);
  }
});

test("fontes institucionais da Everest são verificáveis no domínio oficial", () => {
  const institutional = content.sources.filter(source => source.type === "institucional");
  for (const source of institutional) {
    assert.ok(source.url.startsWith("https://everestcontabilidade.com/"));
    assert.equal(source.checked, "2026-12-01");
  }
});
