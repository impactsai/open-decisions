// Offline differential experiment. Pass the path to an installed Lean 4.15.0 binary.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { bundleDigest, inputDigest, reference } from '../../../tools/json.mjs';
import { validateBundle } from '../../../tools/validator.mjs';

const fixture = JSON.parse(readFileSync(new URL('../../../examples/valid/pay-simulation.json', import.meta.url)));
const leanFile = fileURLToPath(new URL('ThresholdGates.lean', import.meta.url));
const lean = process.argv[2] ?? 'lean';
const at = fixture.decision.createdAt;
const vectors = [];

// Sweep the entire basis-point domain with the other requirement satisfied.
for (let bp = 0; bp <= 10000; bp++) vectors.push([0, 0, bp, 10000]);

// Cross the failure and evidence states with both sides of each threshold.
const failures = ['error', 'missing', 'unavailable'];
for (const missing of [0, 1]) {
  for (const stale of [0, 1]) {
    for (const score of [0, 1999, 2000, 2001, 9499, 9500, 9501, 10000, ...failures]) {
      for (const supervisor of [0, 10000, ...failures]) {
        vectors.push([missing, stale, score, supervisor]);
      }
    }
  }
}

function evaluation(template, input) {
  if (input === 'missing') return [];
  if (typeof input === 'string') {
    const { value, ...record } = template;
    return [{ ...record, status: input, issue: { code: 'fixture', description: 'Fictional dependency' } }];
  }
  const value = template.value.kind === 'boolean'
    ? { kind: 'boolean', value: input === 10000 }
    : { ...template.value, probabilityBp: input };
  return [{ ...template, value }];
}

const input = vectors.map(v => v.join(' ')).join('\n') + '\n';
const run = spawnSync(lean, ['--run', leanFile], { input, encoding: 'utf8', maxBuffer: 8 * 1024 * 1024 });
if (run.error) throw run.error;
assert.equal(run.status, 0, run.stderr || run.stdout);
const output = run.stdout.trimEnd().split('\n');
const results = output.filter(line => line.startsWith('vector '));
assert.equal(results.length, vectors.length);
assert.doesNotMatch(run.stdout, /sorryAx|declaration uses 'sorry'/);

function seal(bundle) {
  bundle.request.protocolRef = reference(bundle.protocol);
  const requestRef = reference(bundle.request);
  for (const ev of bundle.evaluations) ev.requestRef = requestRef;
  bundle.decision.inputDigest = inputDigest(bundle);
  bundle.integrity.digest = bundleDigest(bundle);
  return bundle;
}

for (const [index, [missing, stale, score, supervisor]] of vectors.entries()) {
  const { specVersion, protocol, request, evaluations, decision, integrity } = structuredClone(fixture);
  if (missing) protocol.evidencePolicy.requiredEvidenceIds.push('urn:example:missing');
  if (stale) request.evidence[0].expiresAt = at;
  const [, outcome, reason] = results[index].split(' ');
  decision.result = { outcome, reasons: [reason] };
  if (outcome === 'eligible') decision.result.selectedOptionId = request.options[0].id;
  const bundle = seal({ specVersion, protocol, request, decision, integrity, evaluations: [
    ...evaluation(evaluations[0], score), ...evaluation(evaluations[1], supervisor),
  ] });
  const checked = validateBundle(bundle);
  assert.ok(checked.valid, JSON.stringify({ input: vectors[index], errors: checked.errors }));
}

for (const [expectedCode, alter] of [
  ['schema', b => { b.specVersion = 'future'; }],
  ['schema', b => { b.protocol.method.id = 'future'; }],
  ['uncalibrated_live', b => { b.request.mode = 'live'; }],
  ['replay_mismatch', b => { b.evaluations[0].value.probabilityBp = 9499; }],
]) {
  const { specVersion, protocol, request, evaluations, decision, integrity } = structuredClone(fixture);
  const bundle = { specVersion, protocol, request, evaluations, decision, integrity };
  alter(bundle);
  const result = validateBundle(seal(bundle));
  assert.ok(!result.valid && result.errors.some(e => e.code === expectedCode));
}
for (const line of output.filter(line => !line.startsWith('vector '))) console.log(line);
console.log('Matched ' + vectors.length + ' threshold replay comparisons and rejected four invalid controls.');
