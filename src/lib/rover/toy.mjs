import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

// The drawings below use millimetres. Bake each rigid part into a single mesh,
// in metres, so the two wheel angles can be driven directly by the simulation.
export function makeToy() {
  const gold = 0xffb51d, amber = 0xe87911, cream = 0xfff3ce, coral = 0xff4736;
  const ink = 0x152032, rubber = 0x212a37, slate = 0x3c4b59, steel = 0x9bb3c0;
  const pi = Math.PI;
  const parts = [];

  function add(geometry, paint, x, y, z) {
    const g = geometry.index ? geometry.toNonIndexed() : geometry;
    g.translate(x, y, z);
    const count = g.getAttribute('position').count;
    const color = new THREE.Color(paint);
    const colors = new Float32Array(count * 3);
    for (let i = 0; i < count; i++) color.toArray(colors, 3 * i);
    g.setAttribute('color', new THREE.BufferAttribute(colors, 3));
    parts.push(g);
  }

  function box(paint, x, y, z, length, width, height, bevel = 0, angle = 0) {
    const g = bevel
      ? new RoundedBoxGeometry(length, width, height, bevel > 20 ? 3 : 1, bevel)
      : new THREE.BoxGeometry(length, width, height);
    add(g.rotateZ(angle), paint, x, y, z);
  }

  function cylinder(paint, x, y, z, radius, depth, axis = 'z', segments = 24) {
    const g = new THREE.CylinderGeometry(radius, radius, depth, segments);
    if (axis === 'z') g.rotateX(pi / 2);
    if (axis === 'x') g.rotateZ(-pi / 2);
    add(g, paint, x, y, z);
  }

  function finish(name, roughness) {
    const geometry = mergeGeometries(parts.splice(0)).scale(.001, .001, .001);
    const mesh = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({
      vertexColors: true, roughness, metalness: .08
    }));
    mesh.name = name;
    mesh.castShadow = mesh.receiveShadow = true;
    return mesh;
  }

  // Undercarriage, bumper, seam and enamel shell.
  box(ink, 0, 0, -30, 500, 358, 102, 35);
  for (const side of [-1, 1]) {
    cylinder(rubber, side * 207, 0, -89, 46, 53, 'y');
    box(steel, side * 278, 0, -26, 41, 332, 46, 16);
  }
  box(amber, 0, 0, 4, 566, 413, 67, 33);
  box(ink, 0, 0, 36, 574, 421, 32, 15);
  box(gold, 0, 0, 89, 575, 426, 106, 49);
  for (const side of [-1, 1]) {
    box(coral, -286, side * 125, 86, 12, 77, 30, 6);
    box(cream, 286, side * 131, 86, 12, 70, 31, 6);
  }

  // The binocular assembly looks slightly up towards the visitor.
  cylinder(slate, 130, 0, 146, 94, 31);
  const headStart = parts.length;
  box(cream, 0, 0, 0, 135, 346, 165, 56);
  box(ink, 50, 0, 0, 65, 317, 142, 32);
  for (const side of [-1, 1]) {
    const y = side * 81;
    cylinder(slate, 80, y, 0, 64, 22, 'x');
    cylinder(0x56e6e2, 92, y, 0, 54, 9, 'x');
    cylinder(0x071832, 97, y, 0, 41, 9, 'x');
    cylinder(0xffffff, 102, y + 13, 15, 13, 3, 'x', 12);
    cylinder(0x9fefff, 102, y - 18, -7, 6, 3, 'x', 10);
    cylinder(amber, 0, side * 170, 0, 35, 12, 'y');
  }
  for (const part of parts.slice(headStart)) part.rotateY(-.26).translate(134, 0, 226);

  // Rear service hatch with a contrasting forward arrow.
  box(amber, -111, 0, 143, 221, 218, 9, 4);
  box(slate, -111, 0, 150, 197, 196, 9, 4);
  for (const side of [-1, 1]) {
    box(cream, -99, side * 30, 157, 88, 28, 6, 2, -side * .86);
    for (let i = 0; i < 4; i++) box(ink, -105 + i * 28, side * 146, 142, 14, 45, 6, 2);
  }

  // Signal pennant on a short mast.
  cylinder(ink, -193, 141, 151, 27, 26);
  cylinder(steel, -193, 141, 284, 7, 262, 'z', 10);
  cylinder(coral, -193, 141, 419, 13, 21, 'z', 12);
  box(coral, -257, 141, 364, 131, 9, 84, 4);
  box(cream, -222, 141, 364, 15, 11, 81);
  const root = finish('Rover', .46);

  function wheel(side) {
    cylinder(rubber, 0, 0, 0, 126, 87, 'y', 36);
    for (let i = 0; i < 20; i++) {
      const angle = i * pi / 10;
      const tread = new THREE.BoxGeometry(25, 95, 12);
      tread.rotateZ(.13 * side).translate(0, 0, 128).rotateY(angle);
      add(tread, ink, 0, 0, 0);
    }
    cylinder(ink, 0, 44 * side, 0, 94, 5, 'y');
    cylinder(gold, 0, 47 * side, 0, 72, 7, 'y');
    cylinder(slate, 0, 52 * side, 0, 42, 8, 'y');
    cylinder(steel, 0, 58 * side, 0, 26, 8, 'y', 6);
    for (let i = 0; i < 5; i++) {
      const angle = 2 * pi * i / 5;
      cylinder(ink, 55 * Math.cos(angle), 51 * side, 55 * Math.sin(angle), 7, 5, 'y', 6);
    }
    const mesh = finish(side > 0 ? 'Left wheel' : 'Right wheel', .82);
    mesh.position.y = .265 * side;
    root.add(mesh);
    return mesh;
  }

  const leftWheel = wheel(1), rightWheel = wheel(-1);
  return {root, leftWheel, rightWheel};
}
