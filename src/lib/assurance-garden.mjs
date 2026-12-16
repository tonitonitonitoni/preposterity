// Pure graph and evidence helpers. The renderer takes any incidence rows;
// the LÖGO adapter below attaches semantics to this exhibit's measured results.
import { transpose } from './loego.mjs';

export const pending = 'pending';
export const states = { pass: 'Pass', fail: 'Fail', pending: 'Needs check' };

export function gardenBeds(rows) {
  const targets = new Set(rows.flatMap(([, checks]) => checks));
  const downstream = new Set(rows.filter(([input]) => targets.has(input)).flatMap(([, checks]) => checks));
  const bed = (id, label, predicate) => ({
    id, label,
    rows: rows.map(([input, checks]) => [input, checks.filter(predicate)]).filter(([, checks]) => checks.length),
  });
  return [
    bed('components', 'Mechanical checks', c => !downstream.has(c)),
    bed('acceptance', 'Acceptance checks', c => downstream.has(c)),
  ].filter(b => b.rows.length);
}

export function affectedChecks(rows, changed) {
  const outgoing = new Map(rows);
  const affected = new Set();
  const queue = [...changed];
  while (queue.length) {
    for (const check of outgoing.get(queue.shift()) || []) {
      if (!affected.has(check)) { affected.add(check); queue.push(check); }
    }
  }
  return affected;
}
export function blankStates(rows) {
  return Object.fromEntries(transpose(rows).map(([check]) => [check, pending]));
}
export function invalidateStates(rows, previous, changed) {
  const next = {...previous};
  for (const check of affectedChecks(rows, changed)) next[check] = pending;
  return next;
}
export function loegoStates(result) {
  return {
    Reachability: result.reachable ? 'pass' : 'fail',
    'Target match': result.targetReached ? 'pass' : 'fail',
    'Joint limits': result.withinLimits ? 'pass' : 'fail',
    'Pot contacts': result.potContacts.length === 0 ? 'pass' : 'fail',
    'Model/geometry agreement': result.agrees ? 'pass' : 'fail',
    'Pose accepted': result.accepted ? 'pass' : 'fail',
  };
}
export function gardenProjection(rows, dual) {
  // A hyperedge is a set of incident vertices. Transposition exchanges
  // vertex and hyperedge roles, not the direction of inference.
  const rooted = dual ? transpose(rows) : rows;
  const flowered = transpose(rooted);
  return { roots: rooted.map(([name]) => name), flowers: flowered.map(([name, members]) => ({ name, members })),
    incidences: rooted.flatMap(([root, members]) => members.map(flower => ({ root, flower }))) };
}
