#!/usr/bin/env python3
"""Compose grabs from the production desktop windows (offscreen fixtures)."""
import json,os,subprocess,tempfile
from pathlib import Path
from validate import adapt
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
for mode in ['red','cyan','work']:
 with tempfile.TemporaryDirectory(prefix='nr-desktop-') as d:
  base=Path(d);shell=adapt(base);desktop=shell/'desktop/Desktop.qml';s=desktop.read_text()
  s=s.replace('    PanelWindow {','    PanelWindow {',1) # adapters already replaced
  s=s.replace('    FixturePanelWindow {\n        screen:', '    FixturePanelWindow {\n        id:wallpaper;screen:',1)
  s=s.replace('model:Hyprland.workspaces.values.filter(w=>w.id>0 && w.monitor && w.monitor.name===root.screen.name)','model:[{id:1},{id:2},{id:3}]')
  s=s.replace('Scope {','''Scope {
    function capture(base){
        wallpaper.width=1280;wallpaper.height=800;rail.width=56;rail.height=800
        wallpaperBody.grabToImage(r=>r.saveToFile(base+"/wallpaper.png"))
        railBody.grabToImage(r=>r.saveToFile(base+"/rail.png"))
        stripBody.grabToImage(r=>r.saveToFile(base+"/strip.png"))
    }
''',1)
  s=s.replace('        Image { anchors.fill:parent;', '        Text { anchors {right:parent.right;bottom:parent.bottom;margins:24};text:"PREVIEW / SYNTHETIC DATA";z:10;color:Theme.muted;font.family:Theme.mono;font.pixelSize:12 }\n        Image { anchors.fill:parent;',1)
  s=s.replace('        color:Theme.base\n', '        color:Theme.base\n        Item { id:wallpaperBody;anchors.fill:parent\n',1)
  s=s.replace('    readonly property bool panelsVisible:', '    }\n    readonly property bool panelsVisible:',1)
  s=s.replace('        Column {', '        Item { id:railBody;anchors.fill:parent\n        Rectangle {anchors.fill:parent;color:Theme.base}\n        Column {',1)
  s=s.replace('    FixturePanelWindow {\n        visible:root.panelsVisible\n        id:strip;', '    }\n    FixturePanelWindow {\n        visible:root.panelsVisible\n        id:strip;',1)
  s=s.replace('id:strip;screen:', 'id:strip;width:1224;screen:')
  s=s.replace('        SystemClock {', '        Item { id:stripBody;anchors.fill:parent\n        Rectangle {anchors.fill:parent;color:Theme.base}\n        SystemClock {',1)
  end=s.rfind('    }\n}')
  s=s[:end]+'        }\n'+s[end:]
  desktop.write_text(s.replace("};", "}\n"))
  (shell/'shell.qml').write_text('''//@ pragma UseQApplication
import QtQuick
import Quickshell
import "desktop"
import qs.services
ShellRoot {
    FontLoader { source:"assets/fonts/BarlowCondensed-SemiBold.ttf" }
    FontLoader { source:"assets/fonts/IBMPlexMono-Regular.ttf" }
    Desktop { id:desk;screen:Quickshell.screens[0] }
    property int stage:0
    Timer { interval:300;running:true;repeat:true;onTriggered:{
        parent.stage++
        if(parent.stage===1){Preferences.ready=true;Preferences.set("appearance","palette",PALETTE);Preferences.set("appearance","stealth",WORK);Windows.active={cls:"Terminal",title:"Local workspace"};Telemetry.compute={cpu:{available:true,value:{percent:17}},memory:{available:true,value:{used:12,total:32}}};Telemetry.observedAt=Date.now();Telemetry.now=Date.now()}
        if(parent.stage===3)desk.capture(OUTPUT)
        if(parent.stage===6)Qt.quit()
    } }
}
'''.replace('PALETTE',json.dumps('underground' if mode=='cyan' else 'corporate')).replace('WORK','true' if mode=='work' else 'false').replace('OUTPUT',json.dumps(str(base))))
  runtime=base/'runtime';runtime.mkdir(mode=0o700)
  env={**os.environ,'PATH':'/nonexistent','DISPLAY':'','QT_QPA_PLATFORM':'offscreen','QT_QPA_PLATFORMTHEME':'','QT_QUICK_BACKEND':'software','XDG_RUNTIME_DIR':str(runtime),'XDG_CONFIG_HOME':str(base/'config'),'DBUS_SESSION_BUS_ADDRESS':'unix:path='+d+'/none','DBUS_SYSTEM_BUS_ADDRESS':'unix:path='+d+'/none','PIPEWIRE_REMOTE':'none','HYPRLAND_INSTANCE_SIGNATURE':''}
  r=subprocess.run(['/usr/bin/qs','-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=10)
  if r.returncode or not (base/'wallpaper.png').exists():print(r.stdout+r.stderr);raise RuntimeError('Desktop capture failed')
  result=Image.open(base/'wallpaper.png').convert('RGBA');result.alpha_composite(Image.open(base/'rail.png').convert('RGBA'),(0,0));result.alpha_composite(Image.open(base/'strip.png').convert('RGBA'),(56,0));result.save(ROOT/'docs/evidence'/f'desktop-{mode}.png')
  print('desktop-'+mode)
