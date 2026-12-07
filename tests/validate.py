#!/usr/bin/env python3
"""Private XDG and D-Bus; offscreen adapter; fixture prevents all mutations."""
import json,os,re,shutil,subprocess,tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def adapt(base):
 shell=base/'shell';shutil.copytree(ROOT/'shell',shell)
 for f in list(shell.rglob('*.qml')):
  s=f.read_text()
  if 'PanelWindow {' in s:
   (f.parent/'FixturePanelWindow.qml').write_text('''import QtQuick
import Quickshell
FloatingWindow {
 implicitWidth:1280;implicitHeight:800
 property FixtureAnchors anchors:FixtureAnchors {}
 property FixtureMargins margins:FixtureMargins {}
 property int exclusionMode:0
 property int exclusiveZone:0
 property bool aboveWindows:true
}
''')
   (f.parent/'FixtureAnchors.qml').write_text('import QtQuick\nQtObject {property bool top:false;property bool bottom:false;property bool left:false;property bool right:false}\n')
   (f.parent/'FixtureMargins.qml').write_text('import QtQuick\nQtObject {property real top:0;property real bottom:0;property real left:0;property real right:0}\n')
   s=s.replace('PanelWindow {','FixturePanelWindow {');s=re.sub(r'^\s*WlrLayershell\.[^\n]+','',s,flags=re.M);f.write_text(s)
 return shell

def main():
 subprocess.run(['python3','-m','unittest','discover','-s',str(ROOT/'tests'),'-v'],check=True,cwd=ROOT)
 for p in [ROOT/'install.sh',ROOT/'uninstall.sh',ROOT/'session',ROOT/'shell/scripts/nrctl',ROOT/'shell/scripts/nrwin']:
  subprocess.run(['bash','-n',str(p)],check=True)
 for p in (ROOT/'hypr').rglob('*.lua'):subprocess.run(['luac','-p',str(p)],check=True)
 with tempfile.TemporaryDirectory(prefix='netrunner-validation-') as folder:
  base=Path(folder);shell=adapt(base)
  # Prevent lock/idle activation, while loading lock in separate compile check.
  s=(shell/'shell.qml').read_text().replace('    Lock {}','').replace('    Idle {}','')
  s=s.replace('import qs.services','import qs.services\nimport qs.core\nimport "services/Rank.js" as Rank\nimport "services/WindowModel.js" as WindowModel')
  s=s.replace('ShellRoot {','''ShellRoot {
    id:harness
    property int step:0
    property bool failed:false
    PanelLifecycle { id:life }
    function check(v,label) { console.log("CHECK "+label+" "+(v?"PASS":"FAIL"));if(!v)failed=true }
    Timer { interval:60;running:true;repeat:true;onTriggered:{
        if(!Preferences.ready && harness.step===0)return
        harness.step++
        switch(harness.step){
        case 1:
            harness.check(Rank.score("Firefox","fire")>Rank.score("My Firefox","fire"),"search name ordering")
            harness.check(Rank.rank({id:"a",name:"Alpha",keywords:["browser"]},"browser",[],[])>=0,"search keywords")
            harness.check(Rank.rank({id:"a",name:"Alpha"},"",["a"],[])>Rank.rank({id:"b",name:"Beta"},"",[],["b"]),"favorites before recents")
            harness.check(Rank.rank({id:"a",name:"Alpha",categories:["Development"]},"development",[],[])>=0,"category search")
            harness.check(Rank.rank({id:"a",name:"Alpha"},"unmatched",[],[])<0,"unmatched applications excluded")
            harness.check(Rank.route([{name:"a"},{name:"b"}],"b","gone").name==="b","monitor hotplug fallback")
            harness.check(Preferences.set("appearance","palette","underground"),"palette preference")
            harness.check(!Preferences.set("appearance","palette","invalid"),"invalid palette rejected")
            life.requested=true;Shell.toggle("scanner");break
        case 3:harness.check(life.interactive && life.retained,"interactive during entrance");Shell.toggle("quickhacks");break
        case 5:Shell.toggle("overview");break
        case 7:Shell.toggle("dashboard");break
        case 9:Shell.toggle("control");break
        case 11:Shell.toggle("notifications");break
        case 13:Shell.toggle("settings");break
        case 15:Shell.toggle("session");break
        case 17:Shell.close();life.requested=false;break
        case 21:harness.check(!life.retained,"surface closes");Preferences.set("motion","mode","disabled");break
        case 24:life.requested=true;break
        case 25:harness.check(life.progress===1,"disabled motion immediate");Preferences.set("appearance","stealth",true);Preferences.flush();break
        case 38:harness.check(!Preferences.pending && !Preferences.dirty,"preferences flushed");console.log(harness.failed?"HARNESS FAIL":"HARNESS PASS");Qt.quit();break
        }
    } }
''')
  (shell/'shell.qml').write_text(s)
  runtime=base/'runtime';runtime.mkdir(mode=0o700)
  # Only allow private preference and read-only telemetry/action-discovery workers.
  commands=base/'bin';commands.mkdir();python=shutil.which('python3')
  allowed=[str(shell/'scripts'/name) for name in ['preferences.py','telemetry.py','actions.py']]
  (commands/'python3').write_text('#!'+python+'\nimport os,sys\nif len(sys.argv)>1 and sys.argv[1] in '+repr(allowed)+':os.execv('+repr(python)+',["python3"]+sys.argv[1:])\nraise SystemExit(125)\n')
  (commands/'dbus-daemon').symlink_to(shutil.which('dbus-daemon'))
  (commands/'python3').chmod(0o700)
  bus=base/'bus.conf';bus.write_text('<busconfig><type>session</type><listen>unix:tmpdir=/tmp</listen><policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy></busconfig>')
  env={**os.environ,'PATH':str(commands),'NETRUNNER_FIXTURE':'1','QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','XDG_CONFIG_HOME':str(base/'config'),'XDG_STATE_HOME':str(base/'state'),'XDG_RUNTIME_DIR':str(runtime),'HYPRLAND_INSTANCE_SIGNATURE':'','WAYLAND_DISPLAY':'missing','DISPLAY':'','PIPEWIRE_REMOTE':'netrunner-unavailable','DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+str(base/'missing-bus')}
  command=[shutil.which('dbus-run-session'),'--config-file='+str(bus),'--',shutil.which('qs'),'-p',str(shell),'--no-color']
  result=subprocess.run(command,env=env,capture_output=True,text=True,timeout=18)
  if 'Failed to bind socket' in result.stderr:
   print('Private D-Bus socket denied; validating with disconnected buses.')
   env['DBUS_SESSION_BUS_ADDRESS']='unix:path='+str(base/'missing-bus')
   result=subprocess.run([shutil.which('qs'),'-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=18)
  output=result.stdout+result.stderr;print(output)
  if result.returncode or 'HARNESS PASS' not in output or 'HARNESS FAIL' in output or 'Failed to load' in output or any(error in output for error in ['TypeError','ReferenceError','Binding loop','Unable to assign']):raise RuntimeError('QML validation failed')
  saved=json.loads((base/'config/netrunner/preferences.json').read_text())
  assert saved['appearance']['palette']=='underground' and saved['appearance']['stealth'] is True
  assert saved['motion']['mode']=='disabled'
 print('Safe validation passed; live/PAM checks are separate.')
if __name__=='__main__':main()
