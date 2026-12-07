pragma Singleton
import QtQuick
import Quickshell
import "Rank.js" as Rank
Singleton {
    id: root
    property string query: ""
    property var results: []
    function score(text,q) { return Rank.score(text,q) }
    function setQuery(value) { query=value; refresh() }
    function favorite(id) {
        var list=Preferences.launcher.favorites.slice(), i=list.indexOf(id)
        if(i<0) list.push(id); else list.splice(i,1)
        Preferences.set("launcher","favorites",list); refresh()
    }
    function launched(id) { Preferences.set("launcher","recents",[id].concat(Preferences.launcher.recents.filter(v=>v!==id)).slice(0,30)) }
    function refresh() {
        var q=query.trim().toLowerCase(), out=[]
        for(var entry of DesktopEntries.applications.values) {
            if(entry.noDisplay) continue
            var rank=Rank.rank(entry,q,Preferences.launcher.favorites,Preferences.launcher.recents)
            if(rank<0) continue
            var id=entry.id || entry.name
            out.push({name:entry.name,sub:entry.genericName || entry.comment || "Application",icon:entry.icon,entry:entry,id:id,
                favorite:Preferences.launcher.favorites.indexOf(id)>=0,group:Preferences.launcher.favorites.indexOf(id)>=0 ? "Favorites" : Preferences.launcher.recents.indexOf(id)>=0 ? "Recent" : "Applications",s:rank})
        }
        results=out.sort((a,b)=>b.s-a.s || a.name.localeCompare(b.name)).slice(0,150)
    }
    Connections { target: DesktopEntries.applications; function onValuesChanged() { root.refresh() } }
    Connections { target: Preferences; function onValuesChanged() { root.refresh() } }
    Component.onCompleted: refresh()
}
