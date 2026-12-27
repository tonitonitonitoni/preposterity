import assert from 'node:assert/strict';
import load from '@mujoco/mujoco';
import { createRover } from '../src/lib/rover/dynamics.mjs';
import { drive } from '../src/lib/rover/controller.mjs';
import { pads as course } from '../src/lib/rover/yard.mjs';
const rover = createRover(await load());
const origin = rover.pose();

function manual(input, ticks) {
  rover.reset();
  assert.deepEqual(rover.pose(), origin);
  for (let i = 0; i < ticks; i++) {
    const command = drive({ mode: 'manual', target: course[0], ...input }, rover.pose());
    rover.step(command.left, command.right);
  }
  return rover.pose();
}

function run(mode, gain) {
  rover.reset();
  let ticks = 0;
  for (const target of course) {
    for (;;) {
      const pose = rover.pose();
      const { left, right, distance } = drive({ mode, gain, target }, pose);
      assert.ok(Math.max(Math.abs(left), Math.abs(right)) <= 0.75 + 1e-12);
      if (distance <= 0.1 && Math.abs(pose.speed) < 0.1) break;
      assert.ok(++ticks < 3000, `${mode} gain ${gain} missed (${target.x}, ${target.y})`);
      rover.step(left, right);
    }
  }
  for (let i = 0; i < 25; i++) rover.step(0, 0);
  const end = rover.pose();
  assert.ok(Math.abs(end.speed) < 0.005);
  assert.ok(Math.hypot(end.x - course.at(-1).x, end.y - course.at(-1).y) <= 0.1);
  console.log(`${mode} gain ${gain} reached all four targets in ${(ticks * 0.02).toFixed(2)} s`);
}

try {
  const steer = { target: course[1], turn: 1, forward: 1, limit: 0.2 };
  for (const mode of ['manual', 'auto', 'pivot']) {
    const { left, right } = drive({ mode, ...steer }, origin);
    assert.ok(Math.abs(right - 0.2) < 1e-12 && left < right && left >= -0.2 - 1e-12);
    if (mode === 'pivot') assert.equal(left, -right);
    else assert.ok(left + right > 0);
  }
  const nearWrap = drive({ mode: 'auto', target: { x: -1, y: -0.01 } }, { ...origin, yaw: Math.PI });
  assert.ok(nearWrap.error > 0 && nearWrap.error < 0.011);
  assert.ok(manual({ forward: -1 }, 50).x < -0.8);
  assert.ok(manual({ turn: 1 }, 50).yaw > 1);
  const start = manual({ forward: 1 }, 8);
  for (let i = 0; i < 50; i++) rover.step(0, 0);
  assert.ok(start.x > 0 && rover.pose().x > start.x && Math.abs(rover.pose().speed) < .005);
  const wall = manual({ forward: 1 }, 300);
  assert.ok(wall.x > 4.65 && wall.x < 4.75 && Math.abs(wall.speed) < 0.01);
  for (const mode of ['auto', 'pivot']) for (const gain of [1, 2, 3, 4]) run(mode, gain);
} finally {
  rover.dispose();
}
