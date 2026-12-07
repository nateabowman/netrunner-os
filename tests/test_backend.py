import copy,importlib.util,json,os,subprocess,tempfile,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def module(name,path):
 spec=importlib.util.spec_from_file_location(name,path);obj=importlib.util.module_from_spec(spec);spec.loader.exec_module(obj);return obj
prefs=module('preferences',ROOT/'shell/scripts/preferences.py')
launch=module('launch',ROOT/'shell/scripts/launch.py')
actions=module('actions',ROOT/'shell/scripts/actions.py')
telemetry=module('telemetry',ROOT/'shell/scripts/telemetry.py')
installer=module('installer',ROOT/'install.py')
class BackendTests(unittest.TestCase):
 def test_preferences_recovery(self):
  with tempfile.TemporaryDirectory() as d:
   store=prefs.Store(d,d);a=copy.deepcopy(store.value);a['appearance']['palette']='underground';store.save(a)
   b=copy.deepcopy(a);b['appearance']['stealth']=True;store.save(b);store.path.write_text('{broken')
   recovered=prefs.Store(d,d);self.assertEqual(recovered.value['appearance']['palette'],'underground');self.assertFalse(recovered.value['appearance']['stealth']);self.assertIn('Recovered',recovered.message)
 def test_preferences_invalid(self):
  for section,key,value in [('appearance','palette','bad'),('appearance','textScale',float('nan')),('launcher','favorites',['a','a']),('idle','lockAfter',999999),('sound','volume',-1)]:
   candidate={'version':1,section:{key:value}}
   with self.assertRaises(ValueError):prefs.validate(candidate)
 def test_launch_arguments_and_cwd(self):
  with tempfile.TemporaryDirectory() as d:
   argv,cwd=launch.prepare({'command':['app','literal $(touch nope)','a b'],'workingDirectory':d},lambda _:True)
   self.assertEqual(argv,['app','literal $(touch nope)','a b']);self.assertEqual(cwd,d)
 def test_terminal_adapter(self):
  argv,cwd=launch.prepare({'command':['app','--flag'],'terminal':True},lambda n:n in ('kitty','app'))
  self.assertEqual(argv,['kitty','-e','app','--flag'])
  with self.assertRaises(ValueError):launch.prepare({'command':['app'],'terminal':True},lambda _:False)
 def test_launch_real_adapter(self):
  with tempfile.TemporaryDirectory() as d:
   out=Path(d)/'launch.txt';script=Path(d)/'launch-fixture.py';script.write_text('import os,sys\nfrom pathlib import Path\nPath(sys.argv[1]).write_text(os.getcwd()+"\\n"+sys.argv[2])\n')
   request={'command':['python3',str(script),str(out),'literal; $HOME'],'workingDirectory':d}
   result=subprocess.run(['python3',str(ROOT/'shell/scripts/launch.py'),json.dumps(request)],capture_output=True,text=True)
   self.assertEqual(result.returncode,0,result.stderr)
   import time
   for _ in range(30):
    if out.exists():break
    time.sleep(.02)
   self.assertEqual(out.read_text(),d+'\nliteral; $HOME')
 def test_action_confirmation(self):
  for name in ('logout','reboot','shutdown'):
   with self.assertRaises(ValueError):actions.command(name)
   self.assertTrue(actions.command(name,True))
  with self.assertRaises(ValueError):actions.command('arbitrary; shutdown')
  self.assertFalse(actions.availability('mute',lambda _:False)['available'])
 def test_action_failure(self):
  result=subprocess.run(['python3',str(ROOT/'shell/scripts/actions.py'),'mute'],env={**os.environ,'NETRUNNER_FIXTURE':'1'},capture_output=True,text=True)
  self.assertNotEqual(result.returncode,0);self.assertIn('blocked',result.stderr)
 def test_telemetry(self):
  self.assertEqual(telemetry.cpu_ticks('cpu 10 0 20 100 5 0 0 0\n'),(135,105))
  data=telemetry.memory('MemTotal: 100 kB\nMemAvailable: 40 kB\nSwapTotal: 20 kB\nSwapFree: 5 kB\n')
  self.assertEqual(data['used'],60*1024);self.assertEqual(data['swapUsed'],15*1024)
  self.assertFalse(telemetry.reading(lambda:(_ for _ in ()).throw(ValueError('unavailable')))['available'])
 def test_install_roundtrip_and_edits(self):
  with tempfile.TemporaryDirectory() as d:
   base=Path(d);ctl=base/'bin/nrctl';ctl.parent.mkdir();ctl.write_text('original')
   self.assertTrue(installer.install(base));self.assertTrue(installer.install(base));self.assertTrue(installer.install(base,uninstall=True));self.assertEqual(ctl.read_text(),'original')
   self.assertTrue(installer.install(base));ctl.write_text('user edit');self.assertFalse(installer.install(base));self.assertFalse(installer.install(base,uninstall=True));self.assertEqual(ctl.read_text(),'user edit')
if __name__=='__main__':unittest.main()

class SystemInstallerTests(unittest.TestCase):
 def test_optional_system_roundtrip(self):
  system=module('system_installer',ROOT/'boot/install-system.py')
  with tempfile.TemporaryDirectory() as d:
   base=Path(d);active=base/'etc/greetd/config.toml';active.parent.mkdir(parents=True);active.write_text('original login')
   for part in ('session','greetd','boot'):self.assertTrue(system.apply(d,part))
   self.assertEqual(active.read_text(),'original login')
   self.assertTrue((base/'etc/greetd/netrunner.toml').exists())
   self.assertTrue(system.apply(d,'uninstall',remove=True));self.assertEqual(active.read_text(),'original login')
