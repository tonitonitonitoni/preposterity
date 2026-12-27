import { loadPhysics } from '../mujoco.mjs';
import { createRover } from './dynamics.mjs';
import { drive } from './controller.mjs';
import { pads, paintFloor, overhead } from './yard.mjs';

export function setupYard(root) {
  const find = selector => root.querySelector(selector);
  const field = key => find('[data-' + key + ']');
  const write = (key, value) => {
    const node = field(key);
    if (node.textContent !== value) node.textContent = value;
  };
  const status = message => write('status',message);
  const select = find('select');
  const canvas = find('canvas');
  const held = new Map();
  const nudges = new Map();
  const fixed = v => Math.abs(v) < .005 ? '0.00' : v.toFixed(2);
  const origin = {x:0,y:0,z:.135,yaw:0,leftAngle:0,rightAngle:0,speed:0};
  let rover, view, loading, frame, lastTime, elapsed;
  let pose = origin, target = pads[0], index = 0, trail = [], ticks = 0;
  let task = 'Ready', active = false, paused = false, wide = false;
  let changed = false, releaseTicks = 0, wheels = [0,0];
  const degrees = angle => Math.round(angle * 180 / Math.PI);
  const runningAuto = () => task === 'Course' || task === 'Go to';
  const params = () => ({
    mode: runningAuto() ? select.value : 'manual', target,
    gain: Number(field('gain').value), limit: Number(field('limit').value)/100,
  });
  function render() {
    view?.draw({pose,target,wide,trail});
    const {distance,error} = drive(params(),pose);
    write('speed', fixed(pose.speed));
    write('heading', degrees(pose.yaw) + '°');
    write('time',(ticks/50).toFixed(2));
    write('goal', index < 0 ? 'Destination' : 'Pad ' + (index+1));
    write('distance',distance.toFixed(2) + ' m away');
    write('position','(' + fixed(pose.x) + ', ' + fixed(pose.y) + ') m');
    write('wheels','Left ' + Math.round(wheels[0]*100) + '% · Right ' + Math.round(wheels[1]*100) + '%');
    write('feedback','Heading error ' + degrees(error) + '°');
    write('mode',paused ? 'Paused' : active && !rover ? 'Loading…' : task);
    field('pause').disabled = !active;
    write('pause',paused ? 'Resume' : 'Pause');
    write('run-label',task === 'Course' ? 'Restart course' : 'Run course');
    write('view',wide ? 'Follow Pip' : 'Show yard');
  }

  async function initView() {
    const floor = paintFloor();
    if (canvas.getContext('webgl2',{antialias:true})) {
      const { scene } = await import('./scene.mjs');
      view = scene(canvas,floor);
    } else {
      field('view').hidden=true;
      view=overhead(canvas,floor);
      status('Overhead view active. Drive with the arrows or run the course.');
    }
    new ResizeObserver(render).observe(canvas);
    render();
  }
  initView().catch(error => {
    console.error(error);
    status('The drawing could not load. Reload the page to try again.');
  });

  function reflectKeys() {
    const dirs = new Set(held.values());
    for (const b of root.querySelectorAll('[data-dir]')) b.toggleAttribute('data-held',dirs.has(b.dataset.dir));
  }
  function clearKeys() { held.clear(); nudges.clear(); reflectKeys(); }
  function stop() {
    cancelAnimationFrame(frame);
    active = paused = false;
    wheels = [0,0];
    clearKeys();
  }
  function reset() {
    stop();
    rover?.reset();
    pose = origin;
    index = ticks = 0;
    target = pads[0];
    task = 'Ready';
    trail = [];
    changed = false;
    status('Back at the centre. Drive by hand or start a fresh course.');
    render();
  }
  function nextPad() {
    target = pads[++index];
    status('Pad ' + index + ' reached. ' + (task === 'Manual' ? 'Drive to pad ' : 'Heading for pad ') + (index+1) + '.');
  }
  function finish() {
    if (task === 'Course') {
      const settings = changed ? 'Settings changed during run' :
        select.selectedOptions[0].text + ', gain ' + params().gain + ', limit ' + field('limit').value + '%';
      if (!field('last').hidden) {
        write('previous', field('last').textContent.replace('Last course','Previous course'));
        field('previous').hidden=false;
      }
      field('last').hidden=false;
      write('last','Last course · ' + settings + ' · ' + (ticks/50).toFixed(2) + ' s');
      status('All four stops in ' + (ticks/50).toFixed(2) + ' simulated seconds. Swap controllers and run again.');
    } else if (task === 'Manual') status('On target! Pick a new spot or keep driving.');
    else status('Pip reached the destination. Pick another spot or take the controls.');
    // Stop the clock on crossing the arrival threshold. Settle the model under
    // zero commands so a subsequent drive doesn't inherit residual motion.
    for (let i=0;i<25;i++) rover.step(0,0);
    pose=rover.pose();
    stop();
    task = 'Arrived';
  }
  function step() {
    const directions = new Set(held.values());
    // A tap can start and finish during the WASM download or between frames.
    for (const [dir,remaining] of nudges) {
      directions.add(dir);
      if (remaining <= 1) nudges.delete(dir);
      else nudges.set(dir,remaining-1);
    }
    const command = drive({
      ...params(),
      forward: directions.has('up') - directions.has('down'),
      turn: directions.has('left') - directions.has('right'),
    },pose);
    wheels = [command.left,command.right];
    rover.step(...wheels);
    ticks++;
    pose = rover.pose();
    const p = trail.at(-1);
    if (!p || Math.hypot(p.x-pose.x,p.y-pose.y) > .115) {
      trail.push(pose);
      if (trail.length > 320) trail.shift();
    }
    const arrived = Math.hypot(target.x-pose.x,target.y-pose.y) <= .1 && Math.abs(pose.speed)<.1;
    if (arrived && (runningAuto() || !directions.size)) {
      if (task !== 'Go to' && index >= 0 && index < pads.length-1) nextPad();
      else finish();
    } else if (task === 'Manual') {
      if (directions.size) releaseTicks = 0;
      else if (++releaseTicks >= 50) {
        stop();
        status(index<0 ? 'Brakes on. Hold a direction to keep driving.' : 'Brakes on. Aim for the centre of pad ' + (index+1) + '.');
      }
    }
  }
  // Keep controller ticks independent of display refresh. Never race to catch
  // up after a suspended tab, missed frame or slow device.
  function animate(now) {
    elapsed += Math.min(100,Math.max(0,now-lastTime));
    lastTime = now;
    if (elapsed < 20) {
      frame=requestAnimationFrame(animate);
      return;
    }
    while (active && elapsed >= 20) {
      step();
      elapsed -= 20;
    }
    render();
    if (active) frame=requestAnimationFrame(animate);
  }
  async function start() {
    active = true;
    paused = false;
    render();
    if (!rover) {
      if (loading) return;
      loading = true;
      try {
        rover = createRover(await loadPhysics());
      } catch(error) {
        console.error(error);
        stop();
        task = 'Ready';
        status('MuJoCo could not load. Check your connection and try again.');
        render();
        return;
      } finally { loading = false; }
    }
    if (!active || paused) return;
    cancelAnimationFrame(frame);
    lastTime = performance.now();
    elapsed = 0;
    frame = requestAnimationFrame(animate);
  }
  function pause() {
    if (!active || paused) return;
    paused = true;
    cancelAnimationFrame(frame);
    clearKeys();
    status('Paused. Resume to continue, or press a direction to take over.');
    render();
  }
  field('pause').onclick = () => {
    if (!paused) return pause();
    status('Resumed. Hold a direction to take the controls.');
    start();
  };
  field('reset').onclick = reset;
  field('run').onclick = () => {
    reset();
    task = 'Course';
    wide = true;
    status('Heading for pad 1. A manual command takes over at any time.');
    start();
  };
  field('view').onclick = () => { wide = !wide; render(); };
  canvas.addEventListener('click',event=>{
    if (!view) return;
    const box = canvas.getBoundingClientRect();
    const point = view.point((event.clientX-box.left)/box.width,(event.clientY-box.top)/box.height);
    if(!point || Math.abs(point.x)>4.55 || Math.abs(point.y)>3.05) {
      status('Pick a spot inside the dashed border, away from the walls.');
      return;
    }
    clearKeys();
    index = pads.findIndex(p=>Math.hypot(point.x-p.x,point.y-p.y)<.43);
    target = index<0 ? point : pads[index];
    task = 'Go to';
    status('Driving to ' + (index<0 ? 'your mark' : 'pad ' + (index+1)) + '.');
    start();
  });
  for (const el of [select,field('limit'),field('gain')]) el.oninput=()=>{
    if (task === 'Course') changed=true;
    write('gain-value',Number(field('gain').value).toFixed(2));
    write('limit-value',field('limit').value + '%');
    write('tip',select.value==='pivot' ? 'Pivot first waits until Pip faces within 20° of the target before driving forward.' :
      'Smooth turns lets Pip start moving forward while still turning.');
    render();
  };

  function press(key,direction) {
    if(held.has(key)) return;
    held.set(key,direction);
    nudges.set(direction,8);
    reflectKeys();
    releaseTicks=0;
    if(task==='Manual' && active && !paused) return;
    if (task==='Arrived' && index===pads.length-1) {
      index=0;
      target=pads[0];
    }
    task='Manual';
    status('You have the controls. Hold forward and a turn together to drive an arc.');
    start();
  }
  function release(key) {
    if (!held.delete(key)) return;
    reflectKeys();
  }
  const keys = {w:'up',a:'left',s:'down',d:'right',arrowup:'up',arrowleft:'left',arrowdown:'down',arrowright:'right'};
  root.addEventListener('keydown',event=>{
    if (event.altKey || event.ctrlKey || event.metaKey || event.target.matches('input,select,summary,a')) return;
    const key = event.key.toLowerCase();
    const direction = Object.hasOwn(keys,key) ? keys[key] : ([' ','enter'].includes(key) && event.target.dataset.dir);
    if (!direction) return;
    event.preventDefault();
    if (!event.repeat) press(key,direction);
  });
  window.addEventListener('keyup',event=>release(event.key.toLowerCase()));
  for (const button of root.querySelectorAll('[data-dir]')) {
    button.onpointerdown=event=>{
      if (event.button!==0) return;
      button.setPointerCapture(event.pointerId);
      press(event.pointerId,button.dataset.dir);
    };
    button.onlostpointercapture=button.onpointerup=button.onpointercancel=e=>release(e.pointerId);
    button.oncontextmenu=e=>e.preventDefault();
    button.onclick=e=>{
      if (e.detail!==0) return; // assistive technology activation
      const key=Symbol();
      press(key,button.dataset.dir);
      setTimeout(()=>release(key),300);
    };
  }
  window.addEventListener('blur',pause);
  document.addEventListener('visibilitychange',()=>{ if (document.hidden) pause(); });
  new IntersectionObserver(([entry])=>{ if (!entry.isIntersecting) pause(); }).observe(canvas);
}
