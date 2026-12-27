// SI units. Two velocity servos drive the wheels through contact with the floor.
// Low-friction ball supports approximate freely rolling front and rear casters.
const modelXML = `<mujoco model="Toy rover">
  <option timestep="0.002" integrator="implicitfast" cone="elliptic"/>
  <default>
    <geom solref=".008 1" friction=".01" condim="3"/>
    <joint axis="0 1 0" armature=".002"/>
    <velocity kv=".8" ctrlrange="-12 12" forcerange="-.9 .9"/>
  </default>
  <worldbody>
    <geom type="plane" size="5 3.5 .1"/>
    <geom type="box" pos="5.05 0 .15" size=".05 3.6 .15"/>
    <geom type="box" pos="-5.05 0 .15" size=".05 3.6 .15"/>
    <geom type="box" pos="0 3.55 .15" size="5 .05 .15"/>
    <geom type="box" pos="0 -3.55 .15" size="5 .05 .15"/>
    <body pos="0 0 .135">
      <freejoint/>
      <geom type="box" size=".30 .22 .075" mass="2.5"/>
      <geom type="sphere" pos=".24 0 -.095" size=".04" mass=".05"/>
      <geom type="sphere" pos="-.24 0 -.095" size=".04" mass=".05"/>
      <body pos="0 .265 0">
        <joint name="left"/>
        <geom type="cylinder" zaxis="0 1 0" size=".135 .0475" mass=".25" friction="1"/>
      </body>
      <body pos="0 -.265 0">
        <joint name="right"/>
        <geom type="cylinder" zaxis="0 1 0" size=".135 .0475" mass=".25" friction="1"/>
      </body>
    </body>
  </worldbody>
  <actuator>
    <velocity joint="left"/>
    <velocity joint="right"/>
  </actuator>
</mujoco>`;

export function createRover(mj) {
  const model = mj.MjModel.from_xml_string(modelXML);
  const data = new mj.MjData(model);

  function step(left, right) {
    const ctrl = data.ctrl;
    ctrl[0] = 12 * left;
    ctrl[1] = 12 * right;
    for (let i = 0; i < 10; i++) mj.mj_step(model, data);
  }

  function reset() {
    mj.mj_resetData(model, data);
  }

  function pose() {
    // Free joint position + quaternion, then the two hinge angles.
    const [x, y, z, w, i, j, k, leftAngle, rightAngle] = data.qpos;
    const yaw = Math.atan2(2 * (w * k + i * j), 1 - 2 * (j * j + k * k));
    const v = data.qvel;
    const speed = v[0] * Math.cos(yaw) + v[1] * Math.sin(yaw);
    return { x, y, z, yaw, leftAngle, rightAngle, speed };
  }

  function dispose() {
    data.delete();
    model.delete();
  }

  return { step, reset, pose, dispose };
}
