// Extrae el contenido del prototipo web "PsicoAPP Estudiantes" (un solo
// archivo HTML) y lo guarda como JSON ordenado en assets/data/.
//
// Uso (desde la raíz del proyecto):
//   node tool/extraer_contenido.mjs <ruta-al-prototipo.html>
//
// El prototipo guarda todo en una línea `const DATA = {...};`. Este script
// la lee, cambia las claves cortas por nombres claros y separa el contenido
// en varios archivos. Si se edita el prototipo, basta volver a ejecutarlo.

import fs from 'node:fs';
import path from 'node:path';

const input = process.argv[2];
if (!input) {
  console.error('Falta la ruta al HTML del prototipo.');
  process.exit(1);
}

const html = fs.readFileSync(input, 'utf8');
const line = html.split('\n').find((l) => l.startsWith('const DATA = '));
if (!line) {
  console.error('No se encontró "const DATA = " en el archivo.');
  process.exit(1);
}
const data = JSON.parse(line.slice('const DATA = '.length).replace(/;\s*$/, ''));

// Colores del prototipo: "--rose-soft" -> "rose". Las variantes sin nombre
// ("--soft", "--track", "--ok-soft") se mapean a nombres explícitos.
const colorName = (token) =>
  ({ '--soft': 'blue', '--track': 'gray', '--ok-soft': 'green' })[token] ??
  token.replace(/^--/, '').replace(/-soft$/, '');

// Categorías y niveles están en el código del prototipo, no en DATA.
const categories = [
  { id: 'clinica', name: 'Clínica', color: 'blue' },
  { id: 'organizacional', name: 'Organizacional', color: 'indigo' },
  { id: 'forense', name: 'Forense', color: 'amber' },
  { id: 'educacional', name: 'Educacional', color: 'green' },
  { id: 'social', name: 'Social', color: 'rose' },
  { id: 'sistemica', name: 'Sistémica', color: 'teal' },
  { id: 'transversal', name: 'Transversal', color: 'gray' },
];
const levels = [
  { id: 'basico', name: 'Básico' },
  { id: 'intermedio', name: 'Intermedio' },
];

const question = (q) => {
  const out = { type: q.type, difficulty: q.d ?? 1 };
  if (q.case) out.case = q.case;
  out.question = q.q;
  for (const k of ['options', 'answer', 'items', 'pairs', 'cats']) {
    if (q[k] !== undefined) out[k === 'cats' ? 'categories' : k] = q[k];
  }
  out.explanation = q.why;
  return out;
};

const modules = data.catalog.map((m) => ({
  id: m.id,
  code: m.code,
  title: m.title,
  description: m.description,
  category: m.category,
  level: m.level,
  lessons: m.lessons.map((l) => ({
    id: l.id,
    title: l.title,
    minutes: l.minutes,
    summary: l.summary,
    keyPoints: l.keyPoints,
    references: l.refs ?? [],
  })),
  references: m.refs ?? [],
  authors: m.authors ?? [],
}));

const quizzes = Object.fromEntries(
  data.catalog.map((m) => [m.id, m.quiz.map(question)]),
);

const references = Object.fromEntries(
  Object.entries(data.refs).map(([id, r]) => [
    id,
    { author: r.a, year: r.y, title: r.t, source: r.s, kind: r.k },
  ]),
);

const schools = data.schools.map(([id, name, bg]) => ({
  id,
  name,
  color: colorName(bg),
}));

const authors = data.authors.map((a) => ({
  id: a.id,
  name: a.name,
  years: a.y,
  birthYear: a.by,
  nationality: a.nat,
  school: a.school,
  areas: a.areas ?? [],
  idea: a.idea,
  concepts: (a.concepts ?? []).map(([term, definition]) => ({ term, definition })),
  works: (a.works ?? []).map(([title, year]) => ({ title, year })),
  related: a.rel ?? [],
  bio: a.bio,
  funFact: a.fun ?? null,
}));

const practice = Object.fromEntries(
  Object.entries(data.areas).map(([id, a]) => [
    id,
    {
      pairs: a.pairs.map(([term, definition]) => ({ term, definition })),
      trueFalse: a.tf.map((t) => ({
        statement: t.q,
        answer: t.answer,
        explanation: t.why,
      })),
    },
  ]),
);

const outDir = path.join('assets', 'data');
fs.mkdirSync(outDir, { recursive: true });
const files = {
  'categories.json': { categories, levels },
  'modules.json': modules,
  'quizzes.json': quizzes,
  'references.json': references,
  'authors.json': authors,
  'schools.json': schools,
  'practice.json': practice,
};
for (const [name, value] of Object.entries(files)) {
  fs.writeFileSync(path.join(outDir, name), JSON.stringify(value, null, 2) + '\n');
}

const nQuiz = Object.values(quizzes).reduce((n, q) => n + q.length, 0);
const nLessons = modules.reduce((n, m) => n + m.lessons.length, 0);
console.log(
  `${modules.length} módulos, ${nLessons} lecciones, ${nQuiz} preguntas, ` +
    `${Object.keys(references).length} referencias, ${authors.length} autores, ` +
    `${schools.length} escuelas -> ${outDir}`,
);
