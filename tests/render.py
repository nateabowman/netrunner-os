#!/usr/bin/env python3
"""Render production panels offscreen with labelled synthetic inputs. No system actions."""
import argparse,json,os,shutil,subprocess,tempfile
from pathlib import Path
from validate import adapt
ROOT=Path(__file__).resolve().parents[1]
def render(width,height,mode,panel,out,scale=1):
 with tempfile.TemporaryDirectory(prefix='nr-render-') as d:
  base=Path(d);shell=adapt(base)
  for adapter in shell.rglob('FixturePanelWindow.qml'):
   s=adapter.read_text().replace('implicitWidth:1280;implicitHeight:800',f'implicitWidth:{width};implicitHeight:{height}');adapter.write_text(s)
  src=(shell/'shell.qml').read_text().replace('    Lock {}','').replace('    Idle {}','')
  src=src.replace('    '+{'scanner':'Scanner','quickhacks':'Quickhacks','overview':'Overview','dashboard':'Dashboard','settings':'Settings','control':'Control'}[panel]+' {}','    '+{'scanner':'Scanner','quickhacks':'Quickhacks','overview':'Overview','dashboard':'Dashboard','settings':'Settings','control':'Control'}[panel]+' { id:targetPanel }')
  src=src.replace('ShellRoot {','''ShellRoot {
    property int stage:0
    Timer { interval:200;running:true;repeat:true;onTriggered:{
        parent.stage++
        if(parent.stage===1){
            Preferences.ready=true
            Preferences.set("appearance","palette",PALETTE)
            Preferences.set("appearance","stealth",WORK)
            Preferences.set("appearance","textScale",SCALE)
            targetPanel.title += " / PREVIEW"
            Shell.toggle(PANEL)
            Search.results=[{id:"terminal",name:"Terminal",sub:"Command line / local session",group:"Favorites",favorite:true,icon:""},{id:"browser",name:"Web Browser",sub:"Browse the web",group:"Favorites",favorite:true,icon:""},{id:"files",name:"Files",sub:"Browse files and folders",group:"Recent",favorite:false,icon:""},{id:"editor",name:"Text Editor",sub:"Edit documents and source code",group:"Applications",favorite:false,icon:""}]
            var stamp=Date.now()/1000
            function sample(value){return {available:true,value:value,observedAt:stamp,error:""}}
            Telemetry.compute={cpu:sample({percent:17.4}),memory:sample({used:12884901888,total:34359738368,swapUsed:0,swapTotal:8589934592}),storage:sample({used:659706976666,total:1099511627776}),uptime:sample(26460)}
            Telemetry.connectivity={interfaces:sample([{name:"wlan0",state:"UP",addresses:["192.0.2.10"],rxPerSecond:430080,txPerSecond:28672}])}
            Telemetry.detail={battery:sample([{percent:76,status:"Discharging"}]),gpu:sample([{name:"GPU example",percent:9,temperature:43}]),processes:sample([{pid:1234,name:"browser",rss:754974720},{pid:2345,name:"editor",rss:188743680}])}
            Telemetry.observedAt=Date.now();Telemetry.now=Date.now();Telemetry.error="PREVIEW FIXTURE · synthetic readings"
            Actions.external=[{id:"mute",label:"Toggle audio mute",available:true},{id:"microphone",label:"Toggle microphone mute",available:true},{id:"brightness-up",label:"Increase brightness",available:false,reason:"No brightness device"},{id:"capture",label:"Capture screen",available:true},{id:"media",label:"Play or pause media",available:true},{id:"logout",label:"Log out",available:true,confirm:true},{id:"reboot",label:"Reboot",available:true,confirm:true},{id:"shutdown",label:"Shut down",available:true,confirm:true}]
        }
        if(parent.stage===5)targetPanel.screenshot(OUTPUT)
        if(parent.stage===8)Qt.quit()
    } }
'''.replace('PALETTE',json.dumps('underground' if mode=='cyan' else 'corporate')).replace('WORK','true' if mode=='work' else 'false').replace('SCALE',str(scale)).replace('PANEL',json.dumps(panel)).replace('OUTPUT',json.dumps(str(out))))
  (shell/'shell.qml').write_text(src)
  runtime=base/'runtime';runtime.mkdir(mode=0o700)
  env={**os.environ,'PATH':'/nonexistent','QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'XDG_RUNTIME_DIR':str(runtime),'DBUS_SESSION_BUS_ADDRESS':'unix:path='+str(base/'none'),'DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'none'),'HYPRLAND_INSTANCE_SIGNATURE':'','PIPEWIRE_REMOTE':'none'}
  result=subprocess.run(['/usr/bin/qs','-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=10)
  log=result.stdout+result.stderr
  if result.returncode or not out.is_file():print(log);raise RuntimeError('Rendering failed')
  unexpected=[line for line in log.splitlines() if any(t in line for t in ['ReferenceError','TypeError','Cannot assign','Unable to assign','Binding loop','Failed to load'])]
  if unexpected:raise RuntimeError('\n'.join(unexpected))
  print(out.name)
def main():
 p=argparse.ArgumentParser();p.add_argument('--full',action='store_true');a=p.parse_args();out=ROOT/'docs/evidence';out.mkdir(parents=True,exist_ok=True)
 for label,w,h,scale in [('laptop',1280,800,1),('1080p',1920,1080,1),('ultrawide',3440,1440,1),('scaled',1536,960,1.25)]:
  for mode in ['red','cyan','work']:
   for panel in (['scanner','quickhacks','dashboard','control','settings','overview'] if a.full else ['scanner','quickhacks','dashboard']):render(w,h,mode,panel,out/f'{label}-{mode}-{panel}.png',scale)
if __name__=='__main__':main()
