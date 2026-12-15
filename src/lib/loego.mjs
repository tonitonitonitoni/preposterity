// LÖGO v1: finite pose challenge. All lengths in metres, angles in radians.
export const target = [0.5, 0, 0.06];
export const potCentre = [0.32, -0.24, 0.06];
export const tolerance = 1e-6;
export const limits = [Math.PI / 3, 5 * Math.PI / 9];

export function poseFor(length, branch) {
  if (![0.3, 0.05].includes(length) || !['up', 'down'].includes(branch)) {
    throw new RangeError('Unknown module or pose');
  }
  const s = branch === 'up' ? 1 : -1;
  const reachable = 0.4 + length >= target[0];
  return { reachable, q: reachable ? [s * Math.atan(3 / 4), -s * Math.PI / 2] : [0, 0] };
}

export function modelXML(length, hasPot, branch) {
  const { q } = poseFor(length, branch);
  return `<mujoco model="LOEGO banana picker">
  <compiler angle="radian"/>
  <option timestep="0.002" gravity="0 0 0"/>
  <default><joint damping="0.5" limited="true"/></default>
  <worldbody>
    <geom name="table" type="plane" size="1.2 0.8 0.05" contype="0" conaffinity="0"/>
    ${hasPot ? '<geom name="flowerpot" type="cylinder" pos="0.32 -0.24 0.06" size="0.05 0.06"/>' : ''}
    <site name="banana" pos="0.5 0 0.06" size="0.018"/>
    <body name="upper_link" pos="0 0 0.06">
      <joint name="shoulder" type="hinge" axis="0 0 1" range="${-limits[0]} ${limits[0]}"/>
      <geom name="link1" type="capsule" fromto="0 0 0 0.4 0 0" size="0.02" density="500"/>
      <site name="base" pos="0 0 0" size="0.012"/>
      <body name="lower_link" pos="0.4 0 0">
        <joint name="elbow" type="hinge" axis="0 0 1" range="${-limits[1]} ${limits[1]}"/>
        <geom name="link2" type="capsule" fromto="0 0 0 ${length} 0 0" size="0.02" density="500"/>
        <site name="tip" pos="${length} 0 0" size="0.012"/>
        <site name="elbow_site" pos="0 0 0" size="0.012"/>
      </body>
    </body>
  </worldbody>
  <keyframe><key name="selected_pose" qpos="${q.join(' ')}"/></keyframe>
</mujoco>`;
}

export function measure(mj, length, hasPot, branch) {
  const pose = poseFor(length, branch);
  const xml = modelXML(length, hasPot, branch);
  const model = mj.MjModel.from_xml_string(xml);
  let data;
  try {
    data = new mj.MjData(model);
    mj.mj_resetDataKeyframe(model, data, 0);
    mj.mj_forward(model, data);
    const site = name => {
      const id = mj.mj_name2id(model, mj.mjtObj.mjOBJ_SITE.value, name);
      if (id < 0) throw new Error('Model site missing: ' + name);
      return Array.from(data.site_xpos.slice(3 * id, 3 * id + 3));
    };
    const points = { base: site('base'), elbow: site('elbow_site'), tip: site('tip'), target: site('banana') };
    const q = Array.from(data.qpos);
    const contactPairs = [];
    const contacts = data.contact;
    for (let i = 0; i < data.ncon; i++) {
      const c = contacts.get(i);
      if (!c) throw new Error('Missing contact');
      const names = [c.geom1, c.geom2].map(id => mj.mj_id2name(model, mj.mjtObj.mjOBJ_GEOM.value, id));
      contactPairs.push({ names, distance: c.dist });
    }
    const error = Math.hypot(...points.tip.map((v, i) => v - points.target[i]));
    const withinLimits = q.length === 2 && q.every((v, i) => Math.abs(v) <= limits[i] + tolerance);
    const targetReached = error <= tolerance;
    const potContacts = contactPairs.filter(c => c.names.includes('flowerpot'));
    // Independently predict the finite-menu geometry, then require agreement.
    const expectedPotContact = hasPot && pose.reachable && branch === 'down';
    const agrees = targetReached === pose.reachable && withinLimits &&
      (potContacts.length > 0) === expectedPotContact;
    const accepted = agrees && pose.reachable && targetReached && withinLimits && potContacts.length === 0;
    return { xml, length, hasPot, branch, ...pose, q, points, error, withinLimits, targetReached,
      contactPairs, potContacts, agrees, accepted, version: mj.mj_versionString() };
  } finally {
    data?.delete();
    model.delete();
  }
}

// This is incidence, not proof or a reversal of an implication.
export const dependencies = [
  ['Link lengths & target', ['Reachability', 'Target match', 'Joint limits', 'Pot contacts']],
  ['Chosen branch', ['Target match', 'Joint limits', 'Pot contacts', 'Model/geometry agreement']],
  ['Flowerpot presence', ['Pot contacts', 'Model/geometry agreement']],
  ['Reachability', ['Model/geometry agreement', 'Pose accepted']],
  ['Target match', ['Model/geometry agreement', 'Pose accepted']],
  ['Joint limits', ['Model/geometry agreement', 'Pose accepted']],
  ['Pot contacts', ['Model/geometry agreement', 'Pose accepted']],
  ['Model/geometry agreement', ['Pose accepted']],
];
export function transpose(rows) {
  const result = new Map();
  for (const [input, checks] of rows) for (const check of checks) {
    if (!result.has(check)) result.set(check, []);
    result.get(check).push(input);
  }
  return [...result];
}
