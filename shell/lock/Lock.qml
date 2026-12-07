import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.core
import qs.services
Scope {
    id:root
    property string message:"Enter your password"
    property string response:""
    property bool responseRequired:false
    property bool echo:false
    function engage(){Shell.close();root.response="";root.message="Authenticating";Shell.locked=true;lock.locked=true;pam.start()}
    function submit(value){if(!responseRequired)return;responseRequired=false;pam.respond(value);root.response=""}
    Connections { target:Shell;function onLockRequested(){if(!lock.locked)root.engage()} }
    PamContext {
        id:pam;config:"login"
        onPamMessage:{root.message=message;root.responseRequired=responseRequired;root.echo=responseVisible}
        onCompleted:result=>{
            root.response="";root.responseRequired=false
            if(result===PamResult.Success){lock.locked=false;Shell.locked=false;Shell.unlocked()}
            else {root.message="Authentication failed. Retry.";Shell.denied()}
        }
        onError:{root.response="";root.responseRequired=false;root.message="Authentication error. Retry."}
    }
    WlSessionLock {
        id:lock
        WlSessionLockSurface {
            color:Theme.base
            Image { anchors.fill:parent;source:Assets.wallpaperSource;fillMode:Image.PreserveAspectCrop;opacity:.3 }
            Column { anchors.centerIn:parent;width:Math.min(460,parent.width-40);spacing:20
                Emblem { width:48;height:48 }
                Text { text:"SESSION LOCKED";color:Theme.white;font.family:Theme.label;font.pixelSize:38 }
                Text { width:parent.width;text:root.message;wrapMode:Text.Wrap;color:Theme.text;font.pixelSize:Theme.bodySize;textFormat:Text.PlainText }
                Field { id:credential;width:parent.width;label:root.message;secret:!root.echo;enabled:root.responseRequired;placeholder:"Authentication response";onAccepted:{var value=text;text="";root.submit(value)}
                    Connections { target:root;function onResponseRequiredChanged(){credential.text="";if(root.responseRequired)credential.forceActiveFocus()} }
                }
                Button { text:"Retry authentication";visible:!pam.active && !root.responseRequired;onClicked:{credential.text="";pam.start()} }
            }
        }
    }
}
