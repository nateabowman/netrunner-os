#!/usr/bin/env python3
import datetime,os,subprocess
from pathlib import Path
base=Path(os.environ.get('XDG_PICTURES_DIR',str(Path.home()/'Pictures')))/'NETRUNNER';base.mkdir(parents=True,exist_ok=True)
path=base/(datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f')+'.png')
subprocess.run(['grim',str(path)],check=True,timeout=15)
print(path)
