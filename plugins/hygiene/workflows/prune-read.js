export const meta = {
  name: 'prune-read',
  description: 'Read a spec prune run\'s candidate files and return only the candidates worth proving',
  phases: [
    { title: 'Enumerate', detail: 'read back the candidate files the session listed' },
    { title: 'Assess', detail: 'one hygiene:spec-assessor per file, or the configured axis agent' },
    { title: 'Fill', detail: 'misplaced, subsumed, over-stubbed — only while the band has room' },
  ],
}

// The reading half of /hygiene:prune-specs — its Step 2 says why it runs here, and
// Step 3 is the rule the ranking below follows.
//
// args: { listFile, count, digest, command, axis, requestDir }
//   listFile    the candidate files, one path per line, written outside the repo
//   count       how many paths the session counted into it
//   digest      fnv1a() of those lines joined by newlines, as Step 1 computed it
//   command     the path of the prune-specs SKILL.md; fill agents read their rule from it
//   axis        the load-bearing tests role Step 1 resolved: { skill }, { agent },
//               or null where none is configured
//   requestDir  the project's request spec directory, or null where it has none

const CAP = 20
// The Workflow runtime aborts a run past this many agent() calls, so a fan-out
// that would cross it is reported as not reached rather than started.
const AGENT_LIMIT = 1000
// The Rails axis's categories, most convictable first. A configured axis may
// name others; they rank after these, in the order they were found.
const AXIS_ORDER = ['tautology', 'dead-code', 'contradiction']
// A free-string category arrives in whatever spelling the agent chose, so it
// is normalised before it is split or ranked: a 'Restated' or 'dead code' that
// slipped past would rank as unknown, or reach the mutation gate.
const normCategory = c => String(c || '').trim().toLowerCase().replace(/[\s_]+/g, '-')
const axisRank = c => {
  const i = AXIS_ORDER.indexOf(c)
  return i === -1 ? AXIS_ORDER.length : i
}

const LIST = {
  type: 'object',
  properties: { files: { type: 'array', items: { type: 'string' } } },
  required: ['files'],
}

const ASSESSED = {
  type: 'object',
  properties: {
    assessed: { type: 'boolean', description: 'false if the file could not be assessed' },
    reason: { type: 'string', description: 'why not, when assessed is false' },
    lines: {
      type: 'array',
      description: 'one per line of the axis output contract; empty when nothing convicted',
      items: {
        type: 'object',
        properties: {
          line: { type: 'string', description: 'the contract line exactly as the axis writes it' },
          category: { type: 'string', description: "the axis's category for the line: for the Rails axis exactly tautology, dead-code or contradiction, otherwise as the configured axis names it; exactly restated or unassessed where those apply" },
          quoted: { type: 'string', description: 'for restated only: the declaration line and the assertion line, quoted' },
        },
        required: ['line', 'category'],
      },
    },
  },
  required: ['assessed', 'lines'],
}

const PROPOSED = {
  type: 'object',
  properties: {
    assessed: { type: 'boolean', description: 'false if the unit could not be read' },
    reason: { type: 'string' },
    candidates: { type: 'array', items: { type: 'string' }, description: 'one candidate line each, in the shape the rule names' },
  },
  required: ['assessed', 'candidates'],
}

// A truthy axis naming neither is a Step 1 slip, not a project with none
// configured; falling back to own judgment would mislabel the run.
const axisArg = args.axis || null
if (axisArg && !axisArg.skill && !axisArg.agent) {
  return { error: `axis ${JSON.stringify(axisArg)} names neither a skill nor an agent; pass { skill }, { agent } or null` }
}

phase('Enumerate')
const listed = await agent(
  `Read ${args.listFile} and return every non-empty line in it, in order, as files. Do not filter, normalise or add anything.`,
  { label: 'enumerate', phase: 'Enumerate', schema: LIST, effort: 'low' },
)
const files = listed ? listed.files : []

// The list passes through a model on its way here. A dropped, duplicated or
// altered path is a file nobody assessed and nothing reported, and a reorder
// changes which candidates make the band — so the order is checked too.
// 32-bit FNV-1a over code points; Step 1 computes the same in Python.
function fnv1a(text) {
  let h = 0x811c9dc5
  for (const ch of text) {
    h ^= ch.codePointAt(0)
    h = Math.imul(h, 0x01000193) >>> 0
  }
  return h.toString(16).padStart(8, '0')
}
if (files.length !== args.count || fnv1a(files.join('\n')) !== args.digest) {
  return { error: `the ${files.length} paths read back from ${args.listFile} are not the ${args.count} Step 1 listed` }
}
if (1 + files.length > AGENT_LIMIT) {
  return { error: `${files.length} candidate files would pass the workflow's ${AGENT_LIMIT}-agent limit; name a narrower scope` }
}
let spent = 1 + files.length

phase('Assess')
const assessor = axisArg && axisArg.agent ? axisArg.agent : 'hygiene:spec-assessor'
const axisLine = axisArg && axisArg.skill
  ? `Load-bearing tests skill: ${axisArg.skill} — invoke it through the Skill tool and apply it to this file.`
  : axisArg && axisArg.agent
    ? 'Judge whether each example in this file is load-bearing, as your own instructions say.'
    : 'Load-bearing tests skill: none configured — apply your own judgment to whether breaking the code each example covers would break it.'
const assessed = await parallel(files.map(f => () =>
  agent(
    `Spec file: ${f}\n${axisLine}\n\nReturn each line of your output contract as one entry in lines, with its category. Under any restated line, put the declaration line and the assertion line it names, quoted, in quoted. Set assessed to false, with the reason, if you could not assess the file.`,
    { label: `assess:${f}`, phase: 'Assess', agentType: assessor, schema: ASSESSED },
  )))

const unassessedUnits = { assess: [], misplaced: [], subsumed: [], 'over-stubbed': [] }
const failed = (unit, r) => `${unit} — ${r && r.reason ? r.reason : 'agent failed'}`
const axis = []
const restated = []
const unassessedExamples = []
assessed.forEach((r, i) => {
  if (!r || !r.assessed) {
    unassessedUnits.assess.push(failed(files[i], r))
    return
  }
  for (const raw of r.lines) {
    const l = { ...raw, category: normCategory(raw.category) }
    if (l.category === 'restated') restated.push(l)
    else if (l.category === 'unassessed') unassessedExamples.push(l.line)
    else axis.push(l)
  }
})

// Array.prototype.sort is stable, so unknown categories keep their found order.
axis.sort((a, b) => axisRank(a.category) - axisRank(b.category))
const band = axis.slice(0, CAP).map(l => ({ kind: l.category, line: l.line }))
let beyond = axis.length - band.length

const dirname = p => p.replace(/\/[^/]*$/, '')
const requestPrefix = args.requestDir ? args.requestDir.replace(/\/?$/, '/') : null
const FILL = [
  {
    kind: 'misplaced',
    heading: 'misplaced assertions',
    units: requestPrefix ? files.filter(f => f.startsWith(requestPrefix)) : [],
    unit: 'request spec file',
  },
  {
    kind: 'subsumed',
    heading: 'subsumption pairs',
    units: [...new Set(files.map(dirname))],
    unit: 'spec directory (the files directly in it, not its subdirectories; return no candidates if it holds fewer than two examples)',
  },
  {
    kind: 'over-stubbed',
    heading: 'over-stubbed examples',
    units: files,
    unit: 'spec file',
  },
]

const notReached = []
for (const k of FILL) {
  const room = CAP - band.length
  if (room <= 0) {
    notReached.push(`${k.heading}: the band filled before the fill order reached them`)
    continue
  }
  if (!k.units.length) {
    notReached.push(`${k.heading}: ${files.length ? 'the scope held no request specs to propose them from' : 'the scope held no spec files'}`)
    continue
  }
  if (spent + k.units.length > AGENT_LIMIT) {
    notReached.push(`${k.heading}: ${k.units.length} more agents would pass the workflow's ${AGENT_LIMIT}-agent limit; a narrower scope reaches them`)
    continue
  }
  spent += k.units.length
  phase('Fill')
  log(`${room} slots left; proposing ${k.heading} over ${k.units.length} units`)
  const proposed = await parallel(k.units.map(u => () =>
    agent(
      `Read Step 3 of ${args.command} — the paragraph on ${k.heading}, and the paragraph after them on what reading may and may not do — and apply it to this one ${k.unit}: ${u}\n\nPropose only; prove nothing and change no file. Return each candidate as one line in the shape that paragraph names. Set assessed to false, with the reason, if you could not read it.`,
      { label: `${k.kind}:${u}`, phase: 'Fill', schema: PROPOSED },
    )))
  const found = []
  proposed.forEach((r, i) => {
    if (!r || !r.assessed) {
      unassessedUnits[k.kind].push(failed(k.units[i], r))
      return
    }
    found.push(...r.candidates)
  })
  band.push(...found.slice(0, room).map(line => ({ kind: k.kind, line })))
  beyond += Math.max(0, found.length - room)
}

return { files: files.length, band, restated, beyond, unassessedExamples, unassessedUnits, notReached }
