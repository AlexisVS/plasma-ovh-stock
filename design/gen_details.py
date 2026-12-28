from gen import *
BACK=btn('<path d="M10 3L5 8l5 5"/>')
ST={"in":("in","En stock"),"out":("out","Rupture"),"ask":("ask","Sur demande"),"":("","")}
def opt(kind,name,price,st="",sel=False):
    k,t=ST[st]
    return f'<div class="o {"sel" if sel else ""}"><i class="{kind}"></i><span class="on">{name}</span><span class="st s-{k}">{t}</span><span class="p">{price}</span></div>'
def det(name,badge,bk,specs,groups,total,sub,b):
    h=f'<div class="pop"><div class="hd">{BACK}<b>{name}</b><span class="sp"></span><span class="bdg b-{bk}">{badge}</span></div><dl>'+''.join(f'<dt>{a}</dt><dd>{v}</dd>' for a,v in specs)+'</dl>'
    for t,os in groups: h+=f'<div class="grp">{t}</div>'+''.join(os)
    return h+f'<div class="tot"><div><b>{total}</b><small>{sub}</small></div>{b}</div></div>'
v=det("VPS-3","En stock : Roubaix, Gravelines","in",[("Processeur","6 vCores partagés<br>Fréquence non publiée"),("Mémoire","12 Go"),("Disque","100 Go NVMe"),("Réseau","2 Gbit/s, trafic illimité")],
 [("Sauvegarde automatique",[opt("r","Standard","+ 0,73 €",sel=True),opt("r","Premium","+ 2,96 €")]),
  ("Autres options",[opt("k","Snapshot","+ 0,85 €"),opt("k","Disque en plus, 100 Go","+ 5,22 €"),opt("k","Disque en plus, 500 Go","+ 26,06 €"),opt("k","Windows","+ 20,57 €")])],
 "15,54 € TTC par mois","Sans frais d'installation","<button>Commander à Roubaix</button>")
k=det("KS-5","Sur demande","ask",[("Processeur","Xeon E3-1270 v6<br>4 cœurs, 8 threads, 3,8 à 4,2 GHz"),("Réseau","500 Mbit/s, trafic illimité"),("Lieux","Roubaix, Gravelines, Strasbourg, Limburg")],
 [("Disques",[opt("r","2 × 2 To HDD","inclus","out"),opt("r","2 × 450 Go NVMe","inclus","out"),opt("r","3 × 4 To HDD","+ 10,89 €","ask",True),opt("r","2 × 1,2 To NVMe","+ 21,78 €","ask"),opt("r","3 × 960 Go SSD","+ 36,30 €","ask")]),
  ("Mémoire",[opt("r","32 Go ECC","inclus",sel=True),opt("r","64 Go ECC","+ 9,68 €")])],
 "32,66 € TTC par mois","Puis 21,77 € d'installation, une fois",'<button class="g">Voir chez OVHcloud</button>')
s=det("KS-STOR","En rupture","out",[("Processeur","Xeon-D 1521<br>4 cœurs, 8 threads, 2,4 à 2,7 GHz"),("Mémoire","16 Go ECC"),("Réseau","500 Mbit/s, trafic illimité")],
 [("Disques",[opt("r","4 × 4 To HDD et 500 Go NVMe","inclus","out",True),opt("r","4 × 6 To HDD et 500 Go NVMe","+ 19,36 €","out"),opt("r","6 × 8 To HDD","+ 72,60 €","ask"),opt("r","6 × 12 To HDD","+ 96,80 €","ask")])],
 "29,03 € TTC par mois","Tu seras prévenu à son retour",'<button class="g">Voir chez OVHcloud</button>')
css2=css+'''.row{margin-bottom:0}.bdg{font-size:12px;padding:3px 9px;border-radius:4px;border:1px solid #5b6167;color:#d3d9de}.b-in{border-color:#27ae60;background:#17261d}.b-ask{border-color:#f67400;background:#3d2a1a}
dl{display:grid;grid-template-columns:96px 1fr;gap:4px 12px;padding:13px 14px 6px}dt{color:#a1a9b1}
.o{display:flex;align-items:center;gap:10px;padding:6px 14px}.o.sel{background:#1d3340}.on{flex:1}.o .p{width:78px;text-align:right}.o i{width:16px;height:16px;border:1.5px solid #7f8890;flex:none}.r{border-radius:50%}.k{border-radius:3px}.o.sel i{border:5px solid #3daee9;background:#fcfcfc}
.st{font-size:12px;color:#a1a9b1}.s-ask{color:#f9a25a}.s-in{color:#4fd58a}
.tot{display:flex;justify-content:space-between;align-items:center;margin-top:10px;padding:12px 14px;background:#292c30;border-top:1px solid #3b3f44}'''
def sec(t,c,x): return f'<section><h3>{t}</h3><p class="cap">{c}</p>{x}</section>'
open('details.html','w').write(f'<!doctype html><html lang="fr"><meta charset="utf-8"><title>Détails d\'un serveur</title><style>{css2}</style><h1>Fiche d\'un serveur</h1><p class="intro">Un clic sur une ligne de la baie ouvre sa fiche. La flèche ramène à la baie. Prix TTC par mois, retour du VPS-3 simulé.</p><div class="row">'
 +sec("VPS-3, en stock","Les specs, puis les options avec leur supplément. Le total suit ton choix.",v)+sec("KS-5, sur demande","Chaque configuration de disques a son propre état de stock.",k)+sec("KS-STOR, en rupture","La configuration cochée est celle qui déclenche l'alerte.",s)+'</div></html>')
