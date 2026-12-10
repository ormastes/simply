from selenium import webdriver
from selenium.webdriver.firefox.options import Options
from selenium.webdriver.firefox.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.support.ui import WebDriverWait
from pathlib import Path
from PIL import Image
import io,json,sys,time,hashlib,subprocess,collections,os,shutil,atexit,tempfile
root=Path(__file__).resolve().parents[1]
tmp=Path(tempfile.mkdtemp(prefix='.a11y-',dir=root));atexit.register(shutil.rmtree,tmp,ignore_errors=True)
h=tmp/'harness.html'
h.write_text('<!doctype html><html><body style="margin:0"><iframe id="site" title="Viewport harness" style="width:320px;height:700px;border:0" src="../docs/index.html"></iframe></body></html>')
routes=sorted(p.relative_to(root/'docs').as_posix() for p in (root/'docs').rglob('*.html'))
representative=['index.html','projects.html','tools.html','projects/simple-ide/index.html','projects/simple/index.html','tools/cli-build/index.html','tools/cli-orchestrator/index.html','tools/devhub/index.html']
assert all(x in routes for x in representative)
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
mode=sys.argv[2] if len(sys.argv)>2 else 'full'
if mode.startswith('route:'):
 route=mode.removeprefix('route:');assert route in routes
 representative=[route]
elif mode not in ('full','representative'):
 raise ValueError('expected full, representative, or route:<existing page>')
layout=[]; contrasts=[]; focus=[]
def run(theme):
 o=Options();o.add_argument('-headless');o.binary_location=os.environ.get('FIREFOX_BIN','/snap/firefox/current/usr/lib/firefox/firefox')
 o.set_preference('layout.css.prefers-color-scheme.content-override',2);o.set_preference('ui.systemUsesDarkTheme',int(theme=='dark'));o.set_preference('ui.prefersReducedMotion',1)
 s=Service(os.environ.get('GECKODRIVER_BIN','/snap/bin/geckodriver'),service_args=['--profile-root',str(tmp)],log_output=str(out/f'geckodriver-{theme}.log'))
 d=webdriver.Firefox(service=s,options=o)
 try:
  d.set_page_load_timeout(20)
  for viewport in (1440,320):
   d.switch_to.default_content();d.set_window_size(1440 if viewport==1440 else 600,900)
   if viewport==320:d.get(h.as_uri())
   candidates=routes if mode=='full' else representative
   for path in candidates:
    uri=(root/'docs'/path).as_uri()
    if viewport==320:
     d.switch_to.default_content();d.execute_script('document.getElementById("site").src=arguments[0]',uri)
     d.switch_to.frame(d.find_element(By.ID,'site'))
     WebDriverWait(d,20).until(lambda driver:driver.execute_script('return location.href===arguments[0] && document.readyState==="complete"',uri))
    else:d.get(uri)
    evidence=d.execute_script('''
      const visible=e=>{let r=e.getBoundingClientRect(),s=getComputedStyle(e);return r.width>0&&r.height>0&&s.visibility!=="hidden"&&s.display!=="none"};
      return {width:innerWidth,client:document.documentElement.clientWidth,scroll:document.documentElement.scrollWidth,body:document.body.scrollWidth,
        dark:matchMedia("(prefers-color-scheme: dark)").matches,reduced:matchMedia("(prefers-reduced-motion: reduce)").matches,
        title:document.title,lang:document.documentElement.lang,h1:document.querySelectorAll("h1").length,main:document.querySelectorAll("main").length,unlabelledRegions:[...document.querySelectorAll(".tblwrap")].filter(e=>e.getAttribute("role")!=="region"||!e.getAttribute("aria-label")||e.tabIndex!==0).length,
        emptyLinks:[...document.querySelectorAll("a[href]")].filter(a=>visible(a)&&!(a.innerText.trim()||a.getAttribute("aria-label")||a.getAttribute("title")||[...a.querySelectorAll("img")].some(i=>i.alt))).length,
        motions:[...document.querySelectorAll("*")].filter(e=>{const s=getComputedStyle(e);return s.animationName!=="none"&&s.animationDuration.split(",").some(x=>parseFloat(x)>0)||s.transitionProperty!=="none"&&s.transitionDuration.split(",").some(x=>parseFloat(x)>0)}).length};
    ''')
    row={'theme':theme,'viewport':viewport,'path':path,**evidence}
    row['pass']=evidence['width']==viewport and evidence['scroll']<=evidence['client'] and evidence['body']<=evidence['client'] and evidence['dark']==(theme=='dark') and evidence['reduced'] and bool(evidence['title']) and evidence['lang']=='en' and evidence['h1']==1 and evidence['main']==1 and evidence['unlabelledRegions']==0 and evidence['emptyLinks']==0 and evidence['motions']==0
    layout.append(row)
    if path not in representative:continue
    # Actual keyboard traversal of the first six focusable elements.
    d.execute_script('document.activeElement.blur();scrollTo(0,0)')
    for i in range(6):
     d.switch_to.active_element.send_keys(Keys.TAB)
     k=d.execute_script('''const e=document.activeElement,s=getComputedStyle(e),r=e.getBoundingClientRect();return {tag:e.tagName,text:(e.innerText||e.getAttribute("aria-label")||"").trim().slice(0,80),visible:r.width>0&&r.height>0&&r.bottom>0&&r.top<innerHeight&&r.right>0&&r.left<innerWidth,focus_visible:e.matches(":focus-visible"),outline:s.outlineStyle,width:s.outlineWidth,role:e.getAttribute("role"),label:e.getAttribute("aria-label"),overflow:e.scrollWidth>e.clientWidth,scrollLeft:e.scrollLeft}''')
     # Traversal can exit a short inner document; report actual scope, not a missing target as pass.
     k.update({'theme':theme,'viewport':viewport,'path':path,'tab':i+1})
     k['pass']=(k['tag'] in ('A','BUTTON','INPUT','SELECT','TEXTAREA') or (k['role']=='region' and bool(k['label']))) and k['visible'] and k['focus_visible'] and k['outline']!='none' and float(k['width'].replace('px','') or 0)>0
     if k['role']=='region' and k['overflow']:
      d.switch_to.active_element.send_keys(Keys.ARROW_RIGHT);time.sleep(.15)
      k['keyboard_scroll']=d.execute_script('return document.activeElement.scrollLeft')>k['scrollLeft']
      k['pass']=k['pass'] and k['keyboard_scroll']
     focus.append(k)
     if k['tag']=='BODY':break
    d.execute_script('scrollTo(0,0);document.activeElement.blur()')
    textrows=d.execute_script('''
      const canvas=document.createElement("canvas");canvas.width=canvas.height=1;const ctx=canvas.getContext("2d",{willReadFrequently:true});
      const rgba=s=>{ctx.clearRect(0,0,1,1);ctx.fillStyle=s;ctx.fillRect(0,0,1,1);return Array.from(ctx.getImageData(0,0,1,1).data)};
      const walker=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);const result=[];
      let n;while(n=walker.nextNode()){
        const t=n.textContent.trim();if(!t)continue;const e=n.parentElement,s=getComputedStyle(e);
        if(["SCRIPT","STYLE","NOSCRIPT"].includes(e.tagName)||s.visibility==="hidden"||s.display==="none")continue;
        const range=document.createRange();range.selectNodeContents(n);const fg=rgba(s.color);
        let colors=[fg];
        if(fg[3]==0&&s.backgroundClip==="text"){
          colors=[rgba(s.getPropertyValue("--accent").trim()),rgba(s.getPropertyValue("--accent2").trim())];
        }else if(fg[3]==0)continue;
        const threshold=(parseFloat(s.fontSize)>=24||(parseFloat(s.fontSize)>=18.666&&Number(s.fontWeight)>=700))?3:4.5;
        for(const r of range.getClientRects()){
          if(r.width<1||r.height<1||(innerWidth===320&&(r.bottom<=0||r.top>=innerHeight)))continue;
          // Ignore portions clipped by intentionally scrollable tables.
          let left=Math.max(0,r.left),right=Math.min(innerWidth,r.right);
          for(let p=e.parentElement;p;p=p.parentElement){let q=getComputedStyle(p);if(["auto","scroll","hidden","clip"].includes(q.overflowX)){let z=p.getBoundingClientRect();left=Math.max(left,z.left);right=Math.min(right,z.right)}}
          if(right-left<1)continue;
          result.push({text:t.slice(0,70),selector:e.tagName+"."+String(e.className),colors,threshold,x:[left+(right-left)*.2,left+(right-left)*.5,left+(right-left)*.8],y:r.top+scrollY+r.height*.5});
        }
      }
      return result;
    ''')
    d.execute_script('''const style=document.createElement("style");style.id="__contrast_probe";style.textContent="* {color:transparent!important;-webkit-text-fill-color:transparent!important;text-shadow:none!important;} .hero h1 {background-image:none!important;}";document.head.appendChild(style)''')
    if viewport==320:
     d.switch_to.default_content()
     frame=d.find_element(By.ID,'site')
     image=Image.open(io.BytesIO(frame.screenshot_as_png)).convert('RGB')
     d.switch_to.frame(frame)
    else:image=Image.open(io.BytesIO(d.get_full_page_screenshot_as_png())).convert('RGB')
    d.execute_script('document.getElementById("__contrast_probe").remove()')
    def lum(rgb):
     vals=[x/255 for x in rgb]; vals=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in vals];return .2126*vals[0]+.7152*vals[1]+.0722*vals[2]
    def ratio(f,b):
     a=f[3]/255;fg=[f[i]*a+b[i]*(1-a) for i in range(3)];l1,l2=lum(fg),lum(b);return (max(l1,l2)+.05)/(min(l1,l2)+.05)
    fails=[];minimum=99;total=0
    for r in textrows:
     y=int(r['y']);samples=[(int(x),y) for x in r['x'] if 0<=int(x)<image.width and 0<=y<image.height]
     if not samples:continue
     vals=[(ratio(f,image.getpixel(p)),f,image.getpixel(p)) for p in samples for f in r['colors']]
     worst=min(vals,key=lambda v:v[0]);minimum=min(minimum,worst[0]);total+=1
     if worst[0]+0.0001<r['threshold']:fails.append({'text':r['text'],'selector':r['selector'],'ratio':round(worst[0],3),'required':r['threshold'],'fg':worst[1],'bg':worst[2]})
    contrasts.append({'theme':theme,'viewport':viewport,'path':path,'samples':total,'min_ratio':round(minimum,3) if total else None,'failures':fails,'pass':total>0 and not fails})
  print(theme,'routes/layout',sum(x['theme']==theme for x in layout),'layout failures',sum(x['theme']==theme and not x['pass'] for x in layout),'contrast failures',sum(len(x['failures']) for x in contrasts if x['theme']==theme),flush=True)
 finally:d.quit()
for theme in ['light','dark']:run(theme)
result={'source_revision':subprocess.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip(),'stylesheet_sha256':hashlib.sha256((root/'docs/glass.css').read_bytes()).hexdigest(),'layout':layout,'focus':focus,'contrast':contrasts}
(out/'results.json').write_text(json.dumps(result,indent=2))
print('layout rows',len(layout),'failed',sum(not x['pass'] for x in layout),'focus rows',len(focus),'failed',sum(not x['pass'] for x in focus),'contrast pages',len(contrasts),'failed',sum(not x['pass'] for x in contrasts),flush=True)
for x in contrasts:
 if x['failures']:print(x['theme'],x['path'],len(x['failures']),x['failures'][0],flush=True)

if any(not r['pass'] for group in (layout,focus,contrasts) for r in group):sys.exit(1)
