import fs from "node:fs";
import vm from "node:vm";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "..");
const context = { window: {} };
vm.runInNewContext(fs.readFileSync(path.join(root, "content.js"), "utf8"), context, { filename: "content.js" });
const data = context.window.SDR_CONTENT;
const q = value => `'${String(value).replaceAll("'", "''")}'`;
const lines = [
  "-- Catálogo público do SDR na Prática. Conteúdo de lições e exercícios não é incluído neste seed.",
  `insert into public.courses(id,title,description,published) values('sdr-pratica-v1','SDR na Prática','Trilha inicial independente para formação de SDRs no setor contábil.',true) on conflict(id) do update set title=excluded.title,description=excluded.description,published=excluded.published;`
];
data.units.forEach((unit, ui) => {
  const moduleId = `u${String(ui).padStart(2, "0")}`;
  lines.push(`insert into public.modules(id,course_id,sort_order,title,goal) values(${q(moduleId)},'sdr-pratica-v1',${ui},${q(unit.title)},${q(unit.goal)}) on conflict(id) do update set title=excluded.title,goal=excluded.goal;`);
  unit.lessons.forEach((lesson, li) => {
    const lessonId = `${moduleId}-l${String(li).padStart(2, "0")}`;
    lines.push(`insert into public.lessons(id,module_id,sort_order,title,explanation,example) values(${q(lessonId)},${q(moduleId)},${li},${q(lesson.title)},'', '') on conflict(id) do update set title=excluded.title;`);
  });
});
data.sources.forEach((source, i) => {
  lines.push(`insert into public.knowledge_sources(id,title,url,checked_on,topics) values(${q(`everest-${i}`)},${q(source.title)},${q(source.url)},${q(source.checked)},${q(source.topics)}) on conflict(id) do update set title=excluded.title,url=excluded.url,checked_on=excluded.checked_on,topics=excluded.topics;`);
});
data.services.forEach((service, i) => {
  const sourceId = data.sources.findIndex(s => s.url === service.source.url);
  lines.push(`insert into public.company_services(id,name,purpose,discovery_question,do_not_promise,source_id) values(${q(`service-${i}`)},${q(service.name)},${q(service.purpose)},${q(service.question)},${q(service.caution)},${q(`everest-${sourceId}`)}) on conflict(id) do update set name=excluded.name,purpose=excluded.purpose,discovery_question=excluded.discovery_question,do_not_promise=excluded.do_not_promise,source_id=excluded.source_id;`);
});
lines.push(`insert into public.lesson_sources(lesson_id,source_id) values('u02-l00','everest-0') on conflict do nothing;`);
lines.push(`insert into public.lesson_sources(lesson_id,source_id) values('u02-l01','everest-1') on conflict do nothing;`);
for (let i = 2; i < 6; i++) lines.push(`insert into public.lesson_sources(lesson_id,source_id) values('u02-l02',${q(`everest-${i}`)}) on conflict do nothing;`);
data.scenarios.forEach((scenario, i) => {
  lines.push(`insert into public.simulation_scenarios(id,title,temperature,segment,context) values(${q(`scenario-${i}`)},${q(scenario.title)},${q(scenario.temperature)},${q(scenario.segment)},${q(scenario.context)}) on conflict(id) do update set title=excluded.title,temperature=excluded.temperature,segment=excluded.segment,context=excluded.context,enabled=true;`);
});
const out = path.join(root, "supabase", "seed.sql");
fs.writeFileSync(out, `${lines.join("\n\n")}\n`, "utf8");
console.log(`Generated ${out} with ${data.units.length} units, ${data.units.reduce((n,u)=>n+u.lessons.length,0)} public lesson headings and no lesson or exercise bodies.`);
