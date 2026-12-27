// Both LÖGO activities can use one WASM instance with independent models/data.
let engine;
export function loadPhysics() {
  engine ??= Promise.all([
    import('@mujoco/mujoco'), import('@mujoco/mujoco/mujoco.wasm?url'),
  ]).then(([loader, binary]) => loader.default({ locateFile: () => binary.default }))
    .catch(error => { engine = undefined; throw error; });
  return engine;
}
