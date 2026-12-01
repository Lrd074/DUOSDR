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
  assert.equal(content.sources.length, 6);
  assert.equal(content.services.length, 12);
  for (const service of content.services) {
    assert.ok(content.sources.some(source => source.url === service.source.url));
    assert.ok(service.caution.length > 15);
  }
});

test("todos os dados institucionais apontam para o site oficial", () => {
  for (const source of content.sources) {
    assert.ok(source.url.startsWith("https://everestcontabilidade.com/"));
    assert.equal(source.checked, "2026-11-30");
  }
});
