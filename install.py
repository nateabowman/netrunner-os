#!/usr/bin/env python3
"""Reversible, hashed ownership manifest; active config never touched."""
import argparse,datetime,hashlib,json,os,shutil,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent

def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def install(prefix,dry=False,uninstall=False):
    prefix=Path(prefix).resolve();config=prefix/'config';data=prefix/'data';dest=config/'quickshell/netrunner';manifest=data/'netrunner/install.json'
    if manifest.is_file():record=json.loads(manifest.read_text())
    else:record={'version':1,'files':{},'backups':{}}
    for name in record['files']:
        target=prefix/name
        if target.is_symlink() or any(parent.is_symlink() for parent in target.parents if parent != prefix and prefix in parent.parents):
            raise ValueError('Refusing symlink in owned path: '+name)
    if uninstall:
        conflicts=[]
        for name,h in list(record['files'].items()):
            path=prefix/name
            if path.is_file() and digest(path)!=h:conflicts.append(name);continue
            if dry:continue
            if path.exists():path.unlink()
            saved=record['backups'].get(name)
            if saved:
                path.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(prefix/saved,path)
            record['files'].pop(name,None);record['backups'].pop(name,None)
        if not dry and manifest.exists():
            if record['files']:manifest.write_text(json.dumps(record,indent=2))
            else:manifest.unlink()
        print(json.dumps({'mode':'uninstall','dryRun':dry,'preservedEdits':conflicts}));return not conflicts
    sources=[p for p in ROOT.rglob('*') if p.is_file() and not any(part in ('tests','docs','.git','__pycache__','.installed') for part in p.relative_to(ROOT).parts)]
    changes={str((dest/p.relative_to(ROOT)).relative_to(prefix)):p for p in sources}
    # User executables are tiny wrappers so all runtime paths stay relocatable.
    wrappers={'bin/nrctl':f'#!/usr/bin/env bash\nexec "{dest}/shell/scripts/nrctl" "$@"\n','bin/netrunner-session':f'#!/usr/bin/env bash\nexec "{dest}/session" "$@"\n'}
    for name in list(changes)+list(wrappers):
        target=prefix/name
        if target.is_symlink() or any(parent.is_symlink() for parent in target.parents if parent != prefix and prefix in parent.parents):
            raise ValueError('Refusing symlink destination: '+name)
    conflicts=[name for name in list(changes)+list(wrappers) if name in record['files'] and (prefix/name).exists() and digest(prefix/name)!=record['files'][name]]
    if conflicts:print(json.dumps({'error':'Installed files edited; refusing overwrite','paths':conflicts}));return False
    if dry:print(json.dumps({'mode':'install','dryRun':True,'destination':str(dest),'files':len(changes)+len(wrappers),'activeSessionChanged':False}));return True
    stamp=datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
    for name in list(changes)+list(wrappers):
        path=prefix/name
        if path.is_symlink():raise ValueError('Refusing symlink destination: '+name)
        if path.exists() and name not in record['files']:
            backup=Path('data/netrunner/backups')/stamp/name
            (prefix/backup).parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,prefix/backup);record['backups'][name]=str(backup)
        path.parent.mkdir(parents=True,exist_ok=True)
        if name in changes:shutil.copy2(changes[name],path)
        else:path.write_text(wrappers[name]);path.chmod(0o755)
        record['files'][name]=digest(path)
    manifest.parent.mkdir(parents=True,exist_ok=True);manifest.write_text(json.dumps(record,indent=2)+'\n')
    print(json.dumps({'mode':'install','files':len(record['files']),'destination':str(dest),'activeSessionChanged':False}));return True

def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['dry-run','install','update','uninstall']);p.add_argument('--prefix',default=str(Path.home()/'.local/share/netrunner-alternative'));a=p.parse_args()
    try:return 0 if install(a.prefix,a.mode=='dry-run',a.mode=='uninstall') else 1
    except (OSError,ValueError) as e:print(str(e),file=sys.stderr);return 1
if __name__=='__main__':sys.exit(main())
