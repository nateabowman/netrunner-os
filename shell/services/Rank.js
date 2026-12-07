.pragma library
function score(text, query) {
    var value=(text || "").toLowerCase(), q=query.toLowerCase(), index=value.indexOf(q)
    if (!q) return 0
    if (index===0) return 100
    if (index>0) return /[\s-]/.test(value[index-1]) ? 80 : 55-Math.min(index,30)
    var next=0
    for (var i=0;i<value.length && next<q.length;i++) if(value[i]===q[next]) next++
    return next===q.length ? 10 : -100
}
function rank(entry,query,favorites,recents) {
    var id=entry.id || entry.name, favorite=favorites.indexOf(id)>=0, recent=recents.indexOf(id)
    var scoreValue=query ? Math.max(score(entry.name,query),score(entry.genericName,query)-15,score((entry.keywords||[]).join(" "),query)-20,score((entry.categories||[]).join(" "),query)-30) : 0
    if (scoreValue<0) return -1
    return scoreValue + (favorite ? (query ? 8 : 200) : recent>=0 ? (query ? 4 : 100-recent) : 0)
}
function route(screens,focused,preferred) { return screens.find(s=>s.name===preferred) || screens.find(s=>s.name===focused) || screens[0] || null }
