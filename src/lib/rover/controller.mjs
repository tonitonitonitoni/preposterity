// Differential drive. Wheel radius 0.135 m, servo limit 12 rad/s, track 0.53 m.
const wheelSpeed = 0.135 * 12; // m/s at unit command
const halfTrack = 0.265;
const maxTurn = 2.1; // rad/s
const clamp = (x, bound) => Math.max(-bound, Math.min(bound, x));

// One call per control tick. Positive turn is left, gain is in s⁻¹.
// All modes use the same wheel mixer and return normalized velocity commands.
export function drive({ mode, forward = 0, turn = 0, target, gain = 2, limit = 0.75 }, pose) {
  const dx = target.x - pose.x;
  const dy = target.y - pose.y;
  const distance = Math.hypot(dx, dy);
  const angle = Math.atan2(dy, dx) - pose.yaw;
  const error = distance ? Math.atan2(Math.sin(angle), Math.cos(angle)) : 0;

  let speed = clamp(forward, 1) * limit * wheelSpeed;
  let yawRate = clamp(turn, 1) * maxTurn;
  if (mode === 'auto' || mode === 'pivot') {
    if (distance <= 0.08) return { left: 0, right: 0, distance, error };
    yawRate = clamp(gain * error, maxTurn);
    // Ease off near the target. Pivot waits for alignment within 20° to drive.
    const approach = Math.min(limit * wheelSpeed, gain * 0.85 * distance);
    speed = mode === 'pivot'
      ? approach * Math.max(0, 1 - (error / (Math.PI / 9)) ** 2)
      : approach * Math.max(0, Math.cos(error)) ** 2;
  }

  // Scale both wheels together to preserve the requested curvature.
  const differential = halfTrack * yawRate;
  const scale = Math.max(wheelSpeed, (Math.abs(speed) + Math.abs(differential)) / limit);
  return { left: (speed - differential) / scale, right: (speed + differential) / scale, distance, error };
}
