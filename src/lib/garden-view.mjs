import { blankStates, gardenBeds, gardenProjection, invalidateStates, loegoStates, states } from './assurance-garden.mjs';

const NS = 'http://www.w3.org/2000/svg';
const palette = {
  pass: {fill:'#d9e4cc', ink:'#34583d', mark:'✓'},
  fail: {fill:'#f2d5ca', ink:'#852f25', mark:'×'},
  pending: {fill:'#f0e4bd', ink:'#71552a', mark:'?'},
  input: {fill:'#e7dec7', ink:'#344e41', mark:''},
};
// Decorative vocabulary only. Unknown names receive the generic leaf;
// incidence and all counts come from the graph, never this legend.
const totems = {
  'Link lengths & target': '🐢', 'Chosen branch': '🐈', 'Flowerpot presence': '🪴',
  Reachability: '↔', 'Target match': '◎', 'Joint limits': '∠',
  'Pot contacts': '⊗', 'Model/geometry agreement': '≋', 'Pose accepted': '🍌',
};
const split = (label, max=17) => {
  const lines = [];
  for (const word of label.split(' ')) {
    if (lines.at(-1) && lines.at(-1).length + word.length + 1 <= max) lines[lines.length-1] += ' '+word;
    else lines.push(word);
  }
  return lines;
};
function element(name, attrs={}, value) {
  const el = document.createElementNS(NS, name);
  for (const [key,val] of Object.entries(attrs)) el.setAttribute(key,String(val));
  if (value !== undefined) el.textContent = value;
  return el;
}
const add = (parent,name,attrs,value) => {const el=element(name,attrs,value);parent.append(el);return el;};
const position = (i,n,width) => width*(i+.5)/n;
const nodeName = (group, name, y) => {
  split(name).forEach((line,i) => add(group,'text',{x:0,y:y+i*16,'text-anchor':'middle','font-size':13,'font-weight':600,fill:'#344e41'},line));
};
const symbolName = name => totems[name] || '🍃';
const labelState = s => states[s] || 'Input';
const summarize = vals => {
  const counts = {pass:0,fail:0,pending:0};
  for (const s of vals) if (s in counts) counts[s]++;
  return Object.keys(counts).filter(s=>counts[s]).map(s=>counts[s]+' '+labelState(s).toLowerCase()).join(' · ');
};

export function setupGarden(root, rows) {
  const find = s => root.querySelector(s);
  const beds = gardenBeds(rows);
  const bed = find('[data-garden-bed]'), perspective=find('[data-garden-perspective]'), focus=find('[data-garden-focus]');
  const svg = find('[data-garden-svg]'), table=find('[data-garden-table]'), summary=find('[data-garden-summary]');
  let evidence = blankStates(rows);
  const statusFor = name => evidence[name] || 'input';
  const project = () => gardenProjection(beds.find(b=>b.id===bed.value)?.rows || beds[0].rows,perspective.value==='dual');
  function syncFocus() {
    const projection = project();
    const options = [{name:'',label:'All vines'}, ...projection.flowers.map(f=>({name:f.name,label:f.name}))];
    focus.replaceChildren(...options.map(v=>new Option(v.label,v.name)));
  }
  function draw(projection, dual) {
    const width = Math.max(480, Math.max(projection.roots.length,projection.flowers.length)*136);
    const height=335;
    svg.setAttribute('viewBox',`0 0 ${width} ${height}`);
    svg.style.minWidth=width+'px';
    svg.replaceChildren();
    add(svg,'title',{},dual?'Dual assurance garden':'Assurance garden');
    add(svg,'desc',{},'The same incidence relation as the live text table. Petals describe check results.');
    add(svg,'rect',{width,height,fill:'#f7f4eb',rx:8});
    add(svg,'path',{d:`M0 280 Q ${width/4} 270 ${width/2} 280 T ${width} 280 L ${width} 335 H0 Z`,fill:'#eee8d7'});
    add(svg,'path',{d:`M12 280 H${width-12}`,stroke:'#a6ad94','stroke-width':1.2,fill:'none'});
    // Flower colours are check statuses. In the dual each petal reflects
    // its root check independently, so mixed results stay visible.
    for (const link of projection.incidences) {
      const x1=position(projection.roots.indexOf(link.root),projection.roots.length,width);
      const x2=position(projection.flowers.findIndex(f=>f.name===link.flower),projection.flowers.length,width);
      const active=!focus.value || focus.value===link.flower;
      const state=statusFor(dual?link.root:link.flower);
      const color=palette[state].ink;
      const group=add(svg,'g',{opacity:active?1:.14});
      add(group,'path',{d:`M${x1} 237 C${x1} 185 ${x2} 170 ${x2} 117`,stroke:color,'stroke-width':active&&focus.value?3.4:2.1,'stroke-linecap':'round',fill:'none','stroke-dasharray':state==='pending'?'5 5':'none'});
      const mid=(x1+x2)/2;
      add(group,'path',{d:`M${mid} 176 q-13 -12 -20 -5 q5 10 20 5 q13 12 20 5 q-5 -10 -20 -5`,fill:color,opacity:.77});
    }
    for (const [i,flower] of projection.flowers.entries()) {
      const state=statusFor(flower.name);
      const group=add(svg,'g',{transform:`translate(${position(i,projection.flowers.length,width)} 91)`,opacity:!focus.value||focus.value===flower.name?1:.40});
      const count=flower.members.length;
      for (const [j,member] of flower.members.entries()) {
        const petalState=dual?statusFor(member):state;
        const p=palette[petalState];
        const isClosed=petalState==='pending';
        const angle=(j+.5)*360/count;
        const petal=add(group,'g',{transform:`rotate(${angle})`});
        add(petal,'ellipse',{cx:0,cy:isClosed?-21:-28,rx:isClosed?7:11,ry:isClosed?9:15,fill:p.fill,stroke:p.ink,'stroke-width':1.5});
        if (dual) add(petal,'text',{x:0,y:isClosed?-18:-25,'text-anchor':'middle','font-size':10,fill:p.ink,'font-weight':700,transform:`rotate(${-angle} 0 ${isClosed?-21:-28})`},p.mark);
      }
      const center=dual?palette.input:palette[state];
      add(group,'circle',{r:20,fill:'#fcfaf3',stroke:center.ink,'stroke-width':2});
      add(group,'text',{x:0,y:7,'text-anchor':'middle','font-size':dual?20:24,fill:center.ink},dual?symbolName(flower.name):center.mark);
      nodeName(group,flower.name,-73);
      const mini=dual ? count+(count===1?' check':' checks') : labelState(state);
      add(group,'rect',{x:-48,y:49,width:96,height:17,rx:4,fill:'#f7f4eb'});
      add(group,'text',{y:61,'text-anchor':'middle','font-size':11,fill:center.ink,'font-weight':600},mini);
    }
    for (const [i,name] of projection.roots.entries()) {
      const state=statusFor(name), p=palette[state], g=add(svg,'g',{transform:`translate(${position(i,projection.roots.length,width)} 258)`});
      add(g,'rect',{x:-33,y:-25,width:66,height:50,rx:10,fill:'#e7dec7',stroke:'#344e41','stroke-width':1.6});
      add(g,'circle',{r:18,fill:'#fcfaf3',stroke:'#344e41'});
      add(g,'text',{y:7,'text-anchor':'middle','font-size':23,fill:'#344e41'},symbolName(name));
      if(state!=='input') {
        add(g,'circle',{cx:29,cy:-22,r:10,fill:p.fill,stroke:p.ink});
        add(g,'text',{x:29,y:-18,'text-anchor':'middle','font-size':12,fill:p.ink,'font-weight':700},p.mark);
      }
      nodeName(g,name,45);
    }
  }
  function drawTable(projection, dual) {
    find('[data-garden-col-one]').textContent=dual?'Input or result':'Check';
    find('[data-garden-col-two]').textContent=dual?'Connected checks':'Inputs / prerequisites';
    find('[data-garden-caption]').textContent=dual?'Dual: what changes may affect':'Garden: what each check requires';
    table.replaceChildren(...projection.flowers.map(f=>{
      const tr=document.createElement('tr'), th=document.createElement('th'), members=document.createElement('td'), result=document.createElement('td');
      th.scope='row'; th.textContent=f.name;
      members.textContent=f.members.map(name=>dual?name+' ('+labelState(statusFor(name))+')':name).join('; ');
      result.textContent=dual?summarize(f.members.map(statusFor)):labelState(statusFor(f.name));
      tr.append(th,members,result);
      return tr;
    }));
  }
  function render() {
    const dual=perspective.value==='dual', projection=project();
    find('[data-garden-explanation]').textContent=dual?'Checks are the totems; each flower gathers the checks that use an input. Petals retain individual check outcomes.':'Inputs and intermediate results are the totems. Each flower is a check, with one petal per prerequisite.';
    draw(projection,dual);
    drawTable(projection,dual);
    const total=Object.values(evidence), current=focus.value?projection.flowers.find(f=>f.name===focus.value):null;
    summary.textContent=(current?current.name+': '+current.members.join(', ')+'. ':'')+'All checks: '+summarize(total)+'.';
  }
  bed.addEventListener('change',()=>{syncFocus();render();});
  perspective.addEventListener('change',()=>{syncFocus();render();});
  focus.addEventListener('change',render);
  find('[data-garden-visual]').addEventListener('change',e=>{find('[data-garden-drawing]').hidden=!e.target.checked;});
  syncFocus();
  render();
  return {
    checked(result){ const measured=loegoStates(result); evidence=Object.fromEntries(Object.keys(blankStates(rows)).map(name=>[name,measured[name] || 'pending'])); render(); },
    invalidate(changed){ evidence=invalidateStates(rows,evidence,changed); render(); },
    clear(){ evidence=blankStates(rows); render(); },
  };
}
