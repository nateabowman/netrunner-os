//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
ShellRoot {
    id:root
    property string prompt:Greetd.available?"Select user and session":"greetd socket unavailable"
    property bool needsResponse:false
    property bool echo:false
    property var users:[]
    property var sessions:[{name:"NETRUNNER",command:["/usr/local/bin/netrunner-session"]}]
    property int userIndex:0
    property int sessionIndex:0
    FontLoader { source:Qt.resolvedUrl("assets/fonts/BarlowCondensed-SemiBold.ttf") }
    Process { command:["python3",Qt.resolvedUrl("discover.py").toString().replace("file://","")];running:true;stdout:StdioCollector { onStreamFinished:{try{var r=JSON.parse(text);root.users=r.users;root.sessions=r.sessions}catch(e){root.prompt="User discovery failed"}} } }
    function submit(){if(root.needsResponse){var s=credential.text;credential.text="";root.needsResponse=false;Greetd.respond(s)}else if(Greetd.state===GreetdState.Inactive){credential.text="";Greetd.createSession(user.text)}}
    Connections { target:Greetd
        function onAuthMessage(message,error,responseRequired,echoResponse){root.prompt=message;root.needsResponse=responseRequired;root.echo=echoResponse;credential.text="";if(responseRequired)credential.forceActiveFocus()}
        function onAuthFailure(message){credential.text="";root.needsResponse=false;root.prompt="Authentication failed: "+message;Greetd.cancelSession()}
        function onError(error){credential.text="";root.needsResponse=false;root.prompt=error;Greetd.cancelSession()}
        function onReadyToLaunch(){credential.text="";Greetd.launch(root.sessions[root.sessionIndex].command)}
    }
    FloatingWindow {
        id:window;visible:true;fullscreen:true;color:"#111116";implicitWidth:1280;implicitHeight:800
        Image { anchors.fill:parent;source:Qt.resolvedUrl("assets/wallpaper.svg");fillMode:Image.PreserveAspectCrop;opacity:.4 }
        Column { anchors.centerIn:parent;width:440;spacing:18
            Text { text:"NETRUNNER / AUTHENTICATION";color:"#f1efeb";font.family:"Barlow Condensed";font.pixelSize:34 }
            Text { text:root.prompt;width:parent.width;wrapMode:Text.Wrap;color:"#dfddda";font.pixelSize:16;textFormat:Text.PlainText }
            Rectangle { width:parent.width;height:44;color:"#25242c";border.color:"#ff555f"
                TextInput { id:user;anchors {fill:parent;margins:10}
text:root.users[root.userIndex] || "";color:"#f1efeb";font.pixelSize:18;enabled:Greetd.state===GreetdState.Inactive }
            }
            Row { spacing:10
                Rectangle { width:100;height:36;color:"#25242c";Text{anchors.centerIn:parent;text:"Next user";color:"#f1efeb"}
TapHandler{onTapped:if(Greetd.state===GreetdState.Inactive && root.users.length){root.userIndex=(root.userIndex+1)%root.users.length;user.text=root.users[root.userIndex]}} }
                Rectangle { width:310;height:36;color:"#25242c";Text{anchors.centerIn:parent;text:root.sessions[root.sessionIndex]?root.sessions[root.sessionIndex].name:"NETRUNNER";color:"#f1efeb"}
TapHandler{onTapped:if(Greetd.state===GreetdState.Inactive)root.sessionIndex=(root.sessionIndex+1)%root.sessions.length} }
            }
            Rectangle { width:parent.width;height:44;color:"#25242c";border.color:"#ff555f";visible:root.needsResponse
                TextInput { id:credential;anchors {fill:parent;margins:10}
echoMode:root.echo?TextInput.Normal:TextInput.Password;color:"#f1efeb";font.pixelSize:18;onAccepted:root.submit() }
            }
            Row { spacing:12
                Rectangle { width:150;height:40;color:"#87313f";Text{anchors.centerIn:parent;text:"Continue";color:"#f1efeb"}
TapHandler { onTapped:if(Greetd.available)root.submit() } }
                Rectangle { width:150;height:40;color:"#25242c";Text{anchors.centerIn:parent;text:"Cancel / Retry";color:"#f1efeb"}
TapHandler { onTapped:{credential.text="";root.needsResponse=false;Greetd.cancelSession();root.prompt="Select user and session"} } }
            }
        }
    }
}
