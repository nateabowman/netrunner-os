#!/usr/bin/env python3
"""Optional privileged staging. No activation of greetd or boot defaults."""
import argparse,datetime,hashlib,json,os,shutil,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def apply(sysroot,component,remove=False,dry=False):
 base=Path(sysroot).resolve();manifest=base/'var/lib/netrunner/system-manifest.json'
 record=json.loads(manifest.read_text()) if manifest.exists() else {'files':{},'backups':{}}
 sources={};generated={}
 if component in ('session','greetd'):
  for folder in ('shell','hypr','greeter'):
   for p in (ROOT/folder).rglob('*'):
    if p.is_file() and '__pycache__' not in p.parts:sources['usr/share/netrunner/'+str(p.relative_to(ROOT))]=p
  sources['usr/share/netrunner/session']=ROOT/'session'
  generated['usr/local/bin/netrunner-session']='#!/usr/bin/env bash\nexec /usr/share/netrunner/session "$@"\n'
  generated['usr/share/wayland-sessions/netrunner.desktop']='[Desktop Entry]\nName=NETRUNNER\nType=Application\nExec=/usr/local/bin/netrunner-session\nDesktopNames=Hyprland\n'
 if component=='greetd':
  generated['etc/greetd/netrunner.toml']='[terminal]\nvt = 1\n[default_session]\ncommand = "cage -s -- qs -p /usr/share/netrunner/greeter"\nuser = "greeter"\n'
 if component=='boot':
  for p in (ROOT/'boot/plymouth/netrunner').iterdir():sources['usr/share/plymouth/themes/netrunner/'+p.name]=p
 if remove:
  edits=[]
  for name,h in list(record['files'].items()):
   p=base/name
   if p.exists() and digest(p)!=h:edits.append(name);continue
   if dry:continue
   if p.exists():p.unlink()
   if name in record['backups']:shutil.copy2(base/record['backups'][name],p)
   record['files'].pop(name);record['backups'].pop(name,None)
  if not dry and manifest.exists():
   if record['files']:manifest.write_text(json.dumps(record,indent=2))
   else:manifest.unlink()
  print(json.dumps({'preservedEdits':edits,'removed':not dry}));return not edits
 names=list(sources)+list(generated)
 for name in names:
  p=base/name
  if p.is_symlink():raise ValueError('Refusing symlink: '+name)
  if p.exists() and name in record['files'] and digest(p)!=record['files'][name]:raise ValueError('Preserving user edit: '+name)
 if dry:print(json.dumps({'component':component,'files':names,'activation':False}));return True
 stamp=datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
 for name in names:
  p=base/name
  if p.exists() and name not in record['files']:
   backup=Path('var/lib/netrunner/backups')/stamp/name;(base/backup).parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,base/backup);record['backups'][name]=str(backup)
  p.parent.mkdir(parents=True,exist_ok=True)
  if name in sources:shutil.copy2(sources[name],p)
  else:p.write_text(generated[name]);p.chmod(0o755 if name.startswith('usr/local/bin') else 0o644)
  record['files'][name]=digest(p)
 manifest.parent.mkdir(parents=True,exist_ok=True);manifest.write_text(json.dumps(record,indent=2)+'\n');print('Staged '+component+'; activation is separate.');return True

def main():
 p=argparse.ArgumentParser();p.add_argument('component',choices=['session','greetd','boot','uninstall']);p.add_argument('--sysroot',default='/');p.add_argument('--dry-run',action='store_true');a=p.parse_args()
 try:
  if a.sysroot=='/' and os.geteuid()!=0 and not a.dry_run:raise ValueError('Use sudo for system staging')
  return 0 if apply(a.sysroot,a.component,a.component=='uninstall',a.dry_run) else 1
 except (OSError,ValueError) as e:print(e,file=sys.stderr);return 1
if __name__=='__main__':sys.exit(main())
