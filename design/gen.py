CITIES=["Roubaix","Gravelines","Limburg","Strasbourg","Milan","Varsovie"]
M=[("VPS-3","12 Go, 100 Go NVMe","14,81 €"),("VPS-4","24 Go, 200 Go NVMe","28,42 €"),("KS-5","32 Go, 3 × 4 To","32,66 €"),("KS-STOR","Serveur de stockage","29,03 €")]
def ico(state,s=22):
    c={"off":"#a1a9b1","on":"#fcfcfc","err":"#a1a9b1"}[state]
    led={"off":f'<circle cx="7" cy="7.5" r="1.1" fill="{c}"/><circle cx="7" cy="14.5" r="1.1" fill="{c}"/>',"on":'<circle cx="7" cy="7.5" r="1.7" fill="#27ae60"/><circle cx="7" cy="14.5" r="1.7" fill="#27ae60"/>',"err":""}[state]
    ex={"off":"","on":'<g><rect x="12.5" y="11.5" width="9.5" height="10" rx="5" fill="#27ae60"/><text x="17.2" y="19.3" font-size="8" font-weight="700" fill="#fff" text-anchor="middle">1</text></g>',"err":'<path d="M16.5 10.5l5.5 10h-11z" fill="#f67400"/><path d="M16.5 14v3.2M16.5 18.4v1" stroke="#202326" stroke-width="1.3"/>'}[state]
    return f'<svg width="{s}" height="{s}" viewBox="0 0 22 22" fill="none"><rect x="3.5" y="4.5" width="15" height="6" rx="1" stroke="{c}"/><rect x="3.5" y="11.5" width="15" height="6" rx="1" stroke="{c}"/><path d="M11 7.5h5M11 14.5h5" stroke="{c}"/>{led}{ex}</svg>'
def btn(p): return f'<span class="tb"><svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="#fcfcfc">{p}</svg></span>'
REF=btn('<path d="M13 8a5 5 0 1 1-1.6-3.7M11.5 1.5v3h-3"/>'); CFG=btn('<path d="M2 4.5h7M12 4.5h2M2 11.5h2M7 11.5h7"/><circle cx="10.5" cy="4.5" r="1.5"/><circle cx="5.5" cy="11.5" r="1.5"/>')
def head(): return f'<div class="hd"><b>Stock OVHcloud</b><span class="sp"></span>{REF}{CFG}</div>'
def foot(t,cls=""): return f'<div class="ft {cls}">{t}</div>'
def cell(k): return {"in":'<i class="led in"><svg width="10" height="10" viewBox="0 0 10 10" fill="none" stroke="#fff" stroke-width="1.8"><path d="M2 5.2l2.2 2.2L8 3"/></svg></i>',"out":'<i class="led out"></i>',"ask":'<i class="led ask">?</i>',"unk":'<i class="led unk"></i>'}[k]
def rack(stock,err=False):
    h='<div class="pop">'+head()
    if err: h+='<div class="msg">OVHcloud ne répond pas depuis 14:38. Le stock affiché date d\'avant.</div>'
    h+='<div class="cols"><span></span>'+''.join(f'<span><em class="{"near" if i==0 else ""}">{c}</em></span>' for i,c in enumerate(CITIES))+'</div>'
    for n,s,p in M:
        on=stock and n=="VPS-3"
        ks=["ask","ask","out","ask","out","out"] if n=="KS-5" else (["in","in"]+["out"]*4 if on else ["out"]*6)
        h+=f'<div class="u {"on" if on else ""} {"stale" if err else ""}"><div class="n"><b>{n}</b> <span class="p">{p}</span><small>{s}</small></div>'+''.join(f'<span class="c">{cell(k)}</span>' for k in ks)
        if on: h+='<div class="act"><span>En stock depuis 14:52</span><button>Commander à Roubaix</button></div>'
        h+='</div>'
    return h+foot("Dernière réponse à 14:37, nouvel essai dans 1 min" if err else "Vérifié à 14:53, toutes les minutes")+'</div>'
def liste():
    h='<div class="pop">'+head()+'<div class="grp">En stock</div>'
    h+=f'<div class="li on">{ico("on",32)}<div><b>VPS-3</b><small>Roubaix, Gravelines</small></div><span class="p">14,81 €</span><button>Commander</button></div>'
    h+='<div class="grp">À vérifier</div>'+f'<div class="li">{ico("off",32)}<div><b>KS-5</b><small>Sur demande à Roubaix, Gravelines, Strasbourg</small></div><span class="p">32,66 €</span></div><div class="grp">En rupture</div>'
    for n,p in (("VPS-4","28,42 €"),("KS-STOR","29,03 €")): h+=f'<div class="li dim">{ico("off",32)}<div><b>{n}</b><small>Aucun datacenter en Europe</small></div><span class="p">{p}</span></div>'
    return h+foot("Vérifié à 14:53, toutes les minutes")+'</div>'
def phrase():
    return '<div class="pop">'+head()+f'<div class="big">{ico("on",64)}<h2>Le VPS-3 est de retour</h2><p>12 Go de mémoire, 100 Go NVMe<br>Disponible à Roubaix et Gravelines</p><button>Commander à 14,81 € par mois</button></div><div class="rest">Toujours en rupture : VPS-4, KS-STOR. Sur demande : KS-5.</div>'+foot("Vérifié à 14:53, toutes les minutes")+'</div>'
def panel(st): return f'<div class="panel">{ico(st,26)}</div>'
notif=f'<div class="notif"><div class="nh">Stock OVHcloud<span class="sp"></span>à l\'instant</div><div class="nb">{ico("on",44)}<div><b>VPS-3 en stock à Roubaix</b><p>Aussi à Gravelines. 14,81 € TTC par mois.</p></div></div><div class="na"><button>Commander</button><button class="g">Voir le stock</button></div></div>'
css='''*{box-sizing:border-box;margin:0}body{font:14px/1.35 "Noto Sans",sans-serif;color:#fcfcfc;background:#3a4650;width:1500px;padding:40px}
h1{font-size:26px;font-weight:600}.intro{color:#d3d9de;margin:4px 0 30px;max-width:900px}h3{font-size:17px;font-weight:600;margin-bottom:3px}.cap{color:#d3d9de;margin-bottom:14px;min-height:57px;max-width:440px}
.row{display:grid;grid-template-columns:repeat(3,440px);gap:50px;margin-bottom:44px;align-items:start}
.pop{width:440px;background:#202326;border:1px solid #4a4f54;border-radius:6px;box-shadow:0 6px 22px #0007;overflow:hidden}
.hd{display:flex;align-items:center;gap:4px;padding:7px 8px 7px 14px;background:#292c30;border-bottom:1px solid #3b3f44}.sp{flex:1}.tb{width:30px;height:30px;display:grid;place-items:center}
.ft{padding:8px 14px;color:#a1a9b1;font-size:12px;border-top:1px solid #3b3f44}
button{font:inherit;color:#fcfcfc;background:#27573c;border:1px solid #27ae60;border-radius:5px;padding:5px 12px}button.g{background:#31363b;border-color:#5b6167}
small{display:block;color:#a1a9b1;font-size:12px}.p{color:#d3d9de;font-variant-numeric:tabular-nums}
.cols,.u{display:grid;grid-template-columns:1fr repeat(6,38px);align-items:center;padding:0 12px 0 14px}
.cols{height:74px;align-items:end}.cols span{position:relative;height:100%}.cols em{position:absolute;left:17px;bottom:7px;font-style:normal;font-size:12px;color:#a1a9b1;transform-origin:left bottom;transform:rotate(-48deg);white-space:nowrap}.cols em.near{color:#fcfcfc;font-weight:600}
.u{margin:0 8px 6px;padding:9px 4px 9px 12px;background:#141618;border:1px solid #34383c;border-radius:3px}.u .n .p{margin-left:6px}.u.on{border-color:#27ae60;background:#17261d}.u.stale{opacity:.55}
.c{display:grid;place-items:center}.led{width:18px;height:18px;border-radius:50%;display:grid;place-items:center;font:700 11px "Noto Sans"}.in{background:#27ae60}.out{width:8px;height:2px;border-radius:1px;background:#6b7278}.ask{border:1.5px solid #f67400;color:#f9a25a}
.act{grid-column:1/-1;display:flex;align-items:center;justify-content:space-between;margin-top:9px;padding-right:8px;color:#d3d9de;font-size:13px}
.msg{margin:10px 8px 0;padding:8px 12px;border:1px solid #f67400;background:#3d2a1a;border-radius:4px;font-size:13px}
.grp{padding:11px 14px 4px;color:#a1a9b1;font-size:13px}.li{display:flex;align-items:center;gap:12px;padding:8px 14px}.li>div{flex:1}.li.on{background:#17261d}.li.dim{opacity:.65}
.big{text-align:center;padding:26px 20px 22px}.big h2{font-size:22px;font-weight:600;margin:8px 0 4px}.big p{color:#d3d9de;margin-bottom:16px}.rest{padding:10px 14px;color:#a1a9b1;font-size:13px;border-top:1px solid #3b3f44}
.small{display:grid;grid-template-columns:440px 440px;gap:50px}.panels{display:flex;gap:26px}.panels figure{width:125px}.panel{width:48px;height:44px;background:#202326;border:1px solid #4a4f54;border-radius:4px;display:grid;place-items:center;margin-bottom:8px}figcaption{font-size:13px;color:#d3d9de}
.notif{width:440px;background:#202326;border:1px solid #4a4f54;border-radius:6px;box-shadow:0 6px 22px #0007;padding:10px 14px 12px}.nh{display:flex;font-size:12px;color:#a1a9b1;margin-bottom:8px}.nb{display:flex;gap:12px;align-items:center}.nb p{color:#d3d9de}.na{display:flex;gap:8px;justify-content:flex-end;margin-top:10px}'''
html=f'''<!doctype html><html lang="fr"><meta charset="utf-8"><title>Widget stock OVHcloud, maquettes</title><style>{css}</style><h1>Widget stock OVHcloud</h1><p class="intro">Maquettes avec un retour en stock simulé du VPS-3. Prix TTC par mois.</p>
<div class="row"><section><h3>A. La baie (recommandée)</h3><p class="cap">Une ligne par serveur, un voyant par datacenter, du plus proche au plus loin de Bruxelles.</p>{rack(True)}</section><section><h3>B. La liste</h3><p class="cap">La plus proche des widgets KDE : le disponible en haut, le reste rangé dessous.</p>{liste()}</section><section><h3>C. La réponse</h3><p class="cap">Un seul message et un seul bouton. Très lisible, mais montre peu de détails.</p>{phrase()}</section></div>
<div class="row"><section><h3>A, quand tout est en rupture</h3><p class="cap">L'état actuel. Rien de coloré, sauf le KS-5 à vérifier.</p>{rack(False)}</section><section><h3>A, quand OVHcloud ne répond pas</h3><p class="cap">Les anciennes données restent, estompées, avec un avertissement.</p>{rack(False,True)}</section>
<section><h3>Notification</h3><p class="cap">Elle reste à l'écran jusqu'à ce que tu la fermes.</p>{notif}<div style="height:34px"></div><h3 style="margin-bottom:12px">Icône dans la barre</h3><div class="panels"><figure>{panel("off")}<figcaption>Tout en rupture</figcaption></figure><figure>{panel("on")}<figcaption>1 serveur en stock</figcaption></figure><figure>{panel("err")}<figcaption>Pas de réponse</figcaption></figure></div></section></div></html>'''
open('maquettes.html','w').write(html)
