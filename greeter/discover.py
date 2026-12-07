#!/usr/bin/env python3
import configparser,json,pwd,shlex
from pathlib import Path
users=[u.pw_name for u in pwd.getpwall() if 1000<=u.pw_uid<65534 and u.pw_shell not in ('/usr/bin/nologin','/bin/false','/sbin/nologin')]
sessions=[{'name':'NETRUNNER','command':['/usr/local/bin/netrunner-session']}]
for directory in ['/usr/share/wayland-sessions','/usr/share/xsessions']:
 for path in sorted(Path(directory).glob('*.desktop')):
  try:
   c=configparser.ConfigParser(interpolation=None);c.read(path);e=c['Desktop Entry'];cmd=shlex.split(e['Exec'])
   if not any('%' in a for a in cmd):sessions.append({'name':e.get('Name',path.stem),'command':cmd})
  except (ValueError,KeyError,configparser.Error):pass
print(json.dumps({'users':users,'sessions':sessions}))
