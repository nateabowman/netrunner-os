#!/usr/bin/env python3
"""Explicit, fixed-argv action registry. Confirmed session operations only."""
import json,os,shutil,subprocess,sys
REGISTRY={
 'volume-up':('Increase volume',['wpctl','set-volume','-l','1','@DEFAULT_AUDIO_SINK@','5%+'],False),
 'volume-down':('Decrease volume',['wpctl','set-volume','@DEFAULT_AUDIO_SINK@','5%-'],False),
 'mute':('Toggle audio mute',['wpctl','set-mute','@DEFAULT_AUDIO_SINK@','toggle'],False),
 'microphone':('Toggle microphone mute',['wpctl','set-mute','@DEFAULT_AUDIO_SOURCE@','toggle'],False),
 'brightness-up':('Increase brightness',['brightnessctl','set','5%+'],False),
 'brightness-down':('Decrease brightness',['brightnessctl','set','5%-'],False),
 'capture':('Capture screen',['python3',str(__import__('pathlib').Path(__file__).with_name('capture.py'))],False),
 'media':('Play or pause media',['playerctl','play-pause'],False),
 'media-next':('Next media track',['playerctl','next'],False),
 'logout':('Log out',['hyprctl','dispatch','hl.dsp.exit()'],True),
 'reboot':('Reboot',['systemctl','reboot'],True),
 'shutdown':('Shut down',['systemctl','poweroff'],True),
}
def availability(key,which=shutil.which):
    label,argv,confirm=REGISTRY[key]
    missing=not which(argv[0])
    if key=='capture': missing=not which('grim')
    if key.startswith('brightness'): missing=missing or not any(__import__('pathlib').Path('/sys/class/backlight').glob('*'))
    if key in ('media','media-next') and not missing:
        try: missing=subprocess.run(['playerctl','-l'],capture_output=True,timeout=2).returncode!=0
        except (OSError,subprocess.SubprocessError): missing=True
    return {'id':key,'label':label,'available':not missing,'reason':'Required device or tool unavailable' if missing else '', 'confirm':confirm}
def command(key,confirmed=False):
    if key not in REGISTRY: raise ValueError('Unknown action')
    if REGISTRY[key][2] and not confirmed:raise ValueError('Confirmation required')
    return REGISTRY[key][1].copy()
def main():
    try:
        if sys.argv[1]=='list':print(json.dumps([availability(k) for k in REGISTRY]));return 0
        argv=command(sys.argv[1],sys.argv[2:]==['--confirmed'])
        if os.environ.get('NETRUNNER_FIXTURE')=='1':raise ValueError('Fixture: mutation blocked')
        result=subprocess.run(argv,timeout=20,capture_output=True,text=True)
        print(result.stdout.strip() or ('Completed' if result.returncode==0 else 'Failed'))
        if result.stderr:print(result.stderr.strip(),file=sys.stderr)
        return result.returncode
    except (ValueError,OSError,subprocess.SubprocessError,IndexError) as e:print(str(e),file=sys.stderr);return 1
if __name__=='__main__':sys.exit(main())
