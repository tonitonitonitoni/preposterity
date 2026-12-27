import * as T from 'three';
import { makeToy } from './toy.mjs';

export function scene(canvas, floor) {
  const renderer = new T.WebGLRenderer({canvas, antialias:true});
  renderer.setPixelRatio(Math.min(window.devicePixelRatio,2));
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  const world = new T.Scene();
  world.background = new T.Color(0xd4dece);
  const sky = new T.HemisphereLight(0xfff9f2,0xcfe4ee,1.85);
  sky.position.set(0,0,1);
  const light = new T.DirectionalLight(0xfff1d7,2.1);
  light.position.set(-4,-5,9);
  light.castShadow = true;
  Object.assign(light.shadow.camera,{left:-6.7,right:6.7,bottom:-6.7,top:6.7,near:.5,far:25});
  light.shadow.mapSize.set(2048,2048);
  light.shadow.bias=-.00015;
  light.shadow.normalBias=.006;
  light.shadow.radius=2;
  world.add(sky,light);
  const toy = makeToy();
  world.add(toy.root);
  const texture = new T.CanvasTexture(floor);
  texture.colorSpace=T.SRGBColorSpace;
  texture.anisotropy=Math.min(8,renderer.capabilities.getMaxAnisotropy());
  const mat = new T.Mesh(new T.PlaneGeometry(10,7),new T.MeshStandardMaterial({map:texture}));
  mat.receiveShadow=true;
  world.add(mat);
  function block(x,y,z,w,h,d,color) {
    const mesh=new T.Mesh(new T.BoxGeometry(w,h,d),new T.MeshStandardMaterial({color}));
    mesh.position.set(x,y,z);
    mesh.castShadow=mesh.receiveShadow=true;
    world.add(mesh);
  }
  block(0,0,-.36,100,100,.1,0xd1dbca);
  block(0,0,-.15,10.22,7.22,.28,0x203633);
  for (const s of [-1,1]) {
    block(5.05*s,0,.15,.1,7.2,.3,0x234541);
    block(0,3.55*s,.15,10,.1,.3,0x234541);
    block(5.05*s,0,.304,.102,7.2,.012,0xf7edcf);
    block(0,3.55*s,.304,10,.102,.012,0xf7edcf);
    for (const t of [-1,1]) {
      block(s*5.05,t*3.55,.15,.16,.16,.34,0xe99730);
    }
  }
  const goal = new T.Mesh(new T.RingGeometry(.46,.52,64),new T.MeshBasicMaterial({color:0xffd044}));
  const dots = new T.InstancedMesh(new T.CircleGeometry(.032,10),new T.MeshBasicMaterial({color:0xffe99b}),320);
  dots.frustumCulled=false;
  world.add(goal,dots);
  const matrix=new T.Matrix4();
  const close=new T.PerspectiveCamera(37,1,.04,90);
  const far=new T.OrthographicCamera(-1,1,1,-1,.1,60);
  close.up.set(0,0,1);
  far.up.set(0,0,1);
  far.position.set(0,-5,14);
  far.lookAt(0,0,0);
  const ray=new T.Raycaster();
  const plane=new T.Plane(new T.Vector3(0,0,1),0);
  let camera,width,height;
  function draw({pose,target,trail,wide}) {
    if(width!==canvas.clientWidth || height!==canvas.clientHeight) {
      width=canvas.clientWidth;
      height=canvas.clientHeight;
      renderer.setSize(width,height,false);
      const aspect=width/height;
      const w=Math.max(10.95,7.75*aspect);
      Object.assign(far,{left:-w/2,right:w/2,top:w/(2*aspect),bottom:-w/(2*aspect)});
      close.aspect=aspect;
      close.updateProjectionMatrix();
      far.updateProjectionMatrix();
    }
    camera=wide?far:close;
    const {x,y,z,yaw,leftAngle,rightAngle}=pose;
    close.position.set(x+1.85,y-2.55,2.05);
    close.lookAt(x,y,.17);
    toy.root.position.set(x,y,z);
    toy.root.rotation.z=yaw;
    toy.leftWheel.rotation.y=leftAngle;
    toy.rightWheel.rotation.y=rightAngle;
    goal.position.set(target.x,target.y,.006);
    dots.count=trail.length;
    trail.forEach((p,i)=>dots.setMatrixAt(i,matrix.makeTranslation(p.x,p.y,.004)));
    dots.instanceMatrix.needsUpdate=true;
    renderer.render(world,camera);
  }
  function point(u,v) {
    ray.setFromCamera({x:u*2-1,y:1-v*2},camera);
    return ray.ray.intersectPlane(plane,new T.Vector3());
  }
  return {draw,point};
}
