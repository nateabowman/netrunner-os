#!/usr/bin/env python3
"""Fallback loader: private paths, no bus, no commands, no lock/idle activation."""
import os,subprocess,tempfile
from pathlib import Path
from validate import adapt
with tempfile.TemporaryDirectory(prefix='nr-load-') as d:
 base=Path(d);shell=adapt(base);runtime=base/'runtime';runtime.mkdir(mode=0o700)
 p=shell/'shell.qml';p.write_text(p.read_text().replace('    Idle {}','').replace('ShellRoot {','ShellRoot {\n Timer { interval:1200;running:true;onTriggered:Qt.quit() }'))
 env={**os.environ,'QT_QPA_PLATFORM':'offscreen','QT_QUICK_BACKEND':'software','XDG_CONFIG_HOME':str(base/'config'),'XDG_RUNTIME_DIR':str(runtime),'XDG_STATE_HOME':str(base/'state'),'HYPRLAND_INSTANCE_SIGNATURE':'','DBUS_SESSION_BUS_ADDRESS':'unix:path=/tmp/nr-unavailable','DBUS_SYSTEM_BUS_ADDRESS':'unix:path=/tmp/nr-unavailable','PIPEWIRE_REMOTE':'nr-unavailable','NETRUNNER_FIXTURE':'1','PATH':'/nonexistent'}
 result=subprocess.run(['/usr/bin/qs','-p',str(shell),'--no-color'],env=env,capture_output=True,text=True,timeout=10);print(result.stdout+result.stderr);raise SystemExit(result.returncode)
