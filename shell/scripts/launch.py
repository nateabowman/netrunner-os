#!/usr/bin/env python3
"""Launch parsed desktop argv without a shell; preserve Path and Terminal."""
import json,os,shutil,subprocess,sys

def prepare(entry, which=shutil.which):
    argv=entry.get('command')
    if not isinstance(argv,list) or not argv or any(type(a) is not str or '\0' in a for a in argv): raise ValueError('Invalid desktop command')
    cwd=entry.get('workingDirectory') or None
    if cwd and (not os.path.isabs(cwd) or not os.path.isdir(cwd)): raise ValueError('Desktop working directory unavailable')
    if entry.get('terminal'):
        terminal=next((t for t in ['foot','kitty','alacritty','xterm'] if which(t)),None)
        if not terminal: raise ValueError('No supported terminal installed (foot, kitty, alacritty, xterm)')
        argv=[terminal]+(['-e'] if terminal!='foot' else [])+argv
    if not which(argv[0]): raise ValueError('Executable unavailable: '+argv[0])
    return argv,cwd

def main():
    try:
        argv,cwd=prepare(json.loads(sys.argv[1]))
        if os.environ.get('NETRUNNER_FIXTURE')=='1': raise ValueError('Fixture: launching blocked')
        subprocess.Popen(argv,cwd=cwd,start_new_session=True,stdin=subprocess.DEVNULL,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        print(json.dumps({'ok':True,'state':'submitted'}));return 0
    except (ValueError,OSError,KeyError,IndexError) as e:
        print(str(e),file=sys.stderr);return 1
if __name__=='__main__':sys.exit(main())
