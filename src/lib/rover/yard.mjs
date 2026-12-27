// Floor coordinates use the MuJoCo frame. The same artwork backs both views.
export const pads = [{x:3,y:0}, {x:2,y:2}, {x:-3,y:1}, {x:-2,y:-2}];

export function paintFloor() {
  const floor = document.createElement('canvas');
  floor.width = 2000;
  floor.height = 1400;
  const c = floor.getContext('2d');
  c.translate(1000,700);
  c.scale(200,200);
  const sea = c.createLinearGradient(-5,-3.5,3,4);
  sea.addColorStop(0,'#64958a');
  sea.addColorStop(1,'#396762');
  c.fillStyle = sea;
  c.fillRect(-5,-3.5,10,7);
  // Screen-printed half-metre grid with metre crosses.
  for (let i=-10; i<=10; i++) {
    c.fillStyle = i%2 ? '#deffef15' : '#deffef34';
    c.fillRect(i/2-.004,-3.5,.008,7);
    c.fillRect(-5,i/2-.004,10,.008);
  }
  c.fillStyle = '#eeffe980';
  for (let x=-4;x<=4;x++) for (let y=-3;y<=3;y++) {
    c.fillRect(x-.055,y-.007,.11,.014);
    c.fillRect(x-.007,y-.055,.014,.11);
  }
  c.strokeStyle='#ebedce';
  c.lineWidth=.025;
  c.strokeRect(-4.87,-3.37,9.74,6.74);
  c.setLineDash([.15,.12]);
  c.strokeRect(-4.66,-3.16,9.32,6.32);
  c.setLineDash([]);
  for (const x of [-1,1]) for (const y of [-1,1]) {
    c.save();
    c.scale(x,y);
    c.fillStyle='#ffcf63';
    for(let i=0;i<7;i++) {
      c.beginPath();
      c.moveTo(4.72-i*.145,3.34);
      c.lineTo(4.8-i*.145,3.34);
      c.lineTo(4.72-i*.145,3.2);
      c.lineTo(4.64-i*.145,3.2);
      c.fill();
    }
    c.restore();
  }
  c.textAlign='center';
  c.textBaseline='middle';
  c.fillStyle='#e1f2df99';
  c.font='bold .36px sans-serif';
  c.fillText('L Ö G O',0,-2.8);
  c.font='bold .15px monospace';
  c.fillText('10 m   ×   7 m',0,2.87);
  c.strokeStyle='#e1f2dfaa';
  c.lineWidth=.026;
  for(let i=0;i<4;i++) {
    c.beginPath();
    c.arc(0,0,.56,i*Math.PI/2+.2,(i+1)*Math.PI/2-.2);
    c.stroke();
  }
  pads.forEach(({x,y},i)=>{
    c.beginPath();
    c.arc(x,-y,.41,0,2*Math.PI);
    c.fillStyle='#234946';
    c.fill();
    c.strokeStyle='#e9f4e0';
    c.stroke();
    c.fillStyle='#fff9d8';
    c.font='bold .44px sans-serif';
    c.fillText(i+1,x,-y+.02);
  });
  return floor;
}

// Overhead view for devices without WebGL 2. Physics and controls stay identical.
export function overhead(canvas, floor) {
  const c = canvas.getContext('2d');
  let scale;
  function draw({pose, target, trail}) {
    canvas.width = Math.round(canvas.clientWidth * 2);
    canvas.height = Math.round(canvas.clientHeight * 2);
    scale = Math.min(canvas.width/10.3,canvas.height/7.3);
    c.translate(canvas.width/2,canvas.height/2);
    c.scale(scale,scale);
    c.drawImage(floor,-5,-3.5,10,7);
    c.scale(1,-1);
    c.fillStyle='#ffe89d';
    for (const p of trail) c.fillRect(p.x-.03,p.y-.03,.06,.06);
    c.beginPath();
    c.arc(target.x,target.y,.5,0,2*Math.PI);
    c.lineWidth=.07;
    c.strokeStyle='#ffca48';
    c.stroke();
    c.translate(pose.x,pose.y);
    c.rotate(pose.yaw);
    c.fillStyle='#162937';
    for(const y of [-.27,.27]) c.fillRect(-.14,y-.065,.28,.13);
    c.fillStyle='#ffb51d';
    c.fillRect(-.3,-.22,.6,.44);
    c.fillStyle='#172636';
    for(const y of [-.09,.09]) c.fillRect(.14,y-.065,.14,.13);
    c.beginPath();
    c.moveTo(.36,-.12);
    c.lineTo(.5,0);
    c.lineTo(.36,.12);
    c.fillStyle='white';
    c.fill();
  }
  function point(u,v) {
    return {x:(u-.5)*canvas.width/scale,y:(.5-v)*canvas.height/scale};
  }
  return {draw,point};
}
