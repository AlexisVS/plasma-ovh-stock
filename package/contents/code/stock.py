#!/usr/bin/env python3
"""Lit le catalogue et le stock publics d'OVHcloud et écrit un résumé JSON.

Aucun compte, aucune commande : uniquement des lectures de l'API publique.
Les modèles ne sont pas listés ici : ils viennent du catalogue, donc un nouveau
Kimsufi apparaît tout seul.
"""
import fcntl
import gzip
import json
import os
import re
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

API = "https://eu.api.ovh.com/v1"
TVA = 1.21
VERSION = 5  # à augmenter quand le résumé du catalogue change de forme
CATALOGUE_ECO = 5 * 60
CATALOGUE_VPS = 30 * 60
NOUVEAU = 7 * 86400
REPOS_ALERTE = 30 * 60

# Du plus proche au plus loin de Bruxelles.
VILLES = [
    ("bru", "Bruxelles"), ("rbx", "Roubaix"), ("gra", "Gravelines"), ("ams", "Amsterdam"),
    ("par", "Paris"), ("lim", "Limburg"), ("eri", "Erith"), ("sbg", "Strasbourg"),
    ("zrh", "Zurich"), ("mil", "Milan"), ("prg", "Prague"), ("dln", "Dublin"),
    ("mrs", "Marseille"), ("vie", "Vienne"), ("waw", "Varsovie"), ("sto", "Stockholm"),
    ("mad", "Madrid"), ("sof", "Sofia"),
]
ORDRE = [c for c, _ in VILLES]
NOM = dict(VILLES)
ALIAS = {"fra": "lim", "lon": "eri"}
# ask : du stock est annoncé, mais pas pour une configuration du catalogue. unk : non communiqué.
RANG = {"in": 0, "soon": 1, "ask": 2, "unk": 3, "out": 4}


def lire(chemin):
    demande = urllib.request.Request(API + chemin, headers={
        "Accept-Encoding": "gzip", "User-Agent": "ovh-stock-widget"})
    for essai in (1, 2):
        try:
            with urllib.request.urlopen(demande, timeout=20) as r:
                corps = r.read()
                if r.headers.get("Content-Encoding") == "gzip":
                    corps = gzip.decompress(corps)
                return json.loads(corps)
        except Exception:
            if essai == 2:
                raise
            time.sleep(1)


def ttc(ht):
    return round(ht * TVA + 1e-9, 2)


def mensuel(objet):
    prix = [p["price"] / 1e8 for p in objet["pricings"]
            if p["commitment"] == 0 and p["interval"] == 1 and "renew" in p["capacities"]]
    return max(prix) if prix else 0.0


def installation(objet):
    prix = [p["price"] / 1e8 for p in objet["pricings"]
            if p["commitment"] == 0 and p.get("mode") == "default" and "installation" in p["capacities"]]
    return max(prix) if prix else 0.0


def ville(code):
    code = code.rsplit("-", 1)[-1][:3]
    return ALIAS.get(code, code)


def nombre(x):
    return f"{x:g}".replace(".", ",")


def capacite(go):
    return f"{nombre(go / 1000)} To" if go >= 1000 else f"{go} Go"


def nom_disques(code):
    types = {"sa": "HDD", "sas": "HDD", "nvme": "NVMe", "ssd": "SSD"}
    morceaux = re.findall(r"(\d+)x(\d+)(nvme|ssd|sas|sa)", code)
    return " + ".join(f"{n} × {capacite(int(t))} {types[k]}" for n, t, k in morceaux) or code


def code_commun(code):
    """« ram-32g-ecc-2133-24sk20 » devient « ram-32g-ecc-2133 », le nom utilisé par l'API de stock."""
    return re.sub(r"-\d{2}(sk|sys)\w*(-v\d+)?$", "", code)


def liste_ou(valeurs):
    valeurs = [str(v) for v in dict.fromkeys(valeurs)]
    return " ou ".join(filter(None, [", ".join(valeurs[:-1]), valeurs[-1]])) if valeurs else ""


def nom_memoire(t, code):
    if not t.get("size"):
        m = re.match(r"ram-(\d+)g", code)
        return f"{m[1]} Go" if m else code
    nom = " ".join(filter(None, [f"{t['size']} Go", t.get("ramType"), "ECC" if t.get("ecc") else ""]))
    return nom + (f", {t['frequency']} MHz" if t.get("frequency") else "")


def resume_memoire(ts):
    """Toutes les tailles proposées sur une ligne : « 32 ou 64 Go DDR4 ECC, 2400 MHz »."""
    ts = sorted((t for t in ts if t.get("size")), key=lambda t: t["size"])
    if not ts:
        return ""
    types = liste_ou(t.get("ramType") for t in ts if t.get("ramType"))
    freq = liste_ou(sorted({t["frequency"] for t in ts if t.get("frequency")}))
    nom = " ".join(filter(None, [liste_ou(t["size"] for t in ts) + " Go", types, "ECC" if all(t.get("ecc") for t in ts) else ""]))
    return nom + (f", {freq} MHz" if freq else "")


def technique(objet, produits):
    return ((objet.get("blobs") or {}).get("technical")
            or (produits.get(objet.get("product"), {}).get("blobs") or {}).get("technical") or {})


def nom_debit(t):
    niveau = (t.get("bandwidth") or {}).get("level")
    if not niveau:
        return ""
    return (f"{nombre(niveau / 1000)} Gbit/s" if niveau >= 1000 else f"{niveau} Mbit/s") + ", trafic illimité"


def resumer_eco(cat):
    """Garde les Kimsufi et So you Start vendus en Europe."""
    ajouts = {a["planCode"]: a for a in cat["addons"]}
    produits = {p["name"]: p for p in cat["products"]}
    sortie = []
    for p in cat["plans"]:
        nom, _, cpu = p["invoiceName"].partition(" | ")
        gamme = {"KS": "ks", "SYS": "sys"}.get(nom.split("-")[0])
        if not gamme or re.search(r"-(syd|sgp|mum)$", p["planCode"]):
            continue
        code = p["planCode"]
        c = (technique(p, produits).get("server") or {}).get("cpu") or {}
        coeurs = ""
        if c.get("cores"):
            # L'API compte par processeur, et certains serveurs en ont deux.
            nb = c.get("number") or 1
            coeurs = f"{c['cores'] * nb} cœurs, {c.get('threads', c['cores']) * nb} threads"
            if nb > 1:
                coeurs = f"{nb} processeurs, {coeurs}"
            if c.get("boost"):
                coeurs += f", {nombre(c['boost'])} GHz en boost"
            elif c.get("frequency"):
                coeurs += f", {nombre(c['frequency'])} GHz, boost non publié"
        familles = {f["name"]: f for f in p["addonFamilies"]}

        def choix(famille, nommer):
            f = familles.get(famille) or {"addons": [], "default": None}
            liste = [{"code": code_commun(a), "nom": nommer(a), "prix": ttc(mensuel(ajouts[a])),
                      "defaut": a == f.get("default")} for a in f["addons"] if a in ajouts]
            return sorted(liste, key=lambda o: o["prix"])

        debits = [technique(ajouts[a], produits) for a in familles.get("bandwidth", {}).get("addons", []) if a in ajouts]
        ram = {a: technique(ajouts[a], produits).get("memory") or {}
               for a in familles.get("memory", {}).get("addons", []) if a in ajouts}
        segment = "kimsufi" if gamme == "ks" else "soyoustart"
        sortie.append({
            "id": code, "nom": nom, "gamme": gamme, "prix": ttc(mensuel(p)), "installation": ttc(installation(p)),
            "cpu": cpu or " ".join(filter(None, [c.get("brand"), c.get("model")])) or "Non précisé", "coeurs": coeurs,
            "nbCoeurs": (c.get("cores") or 0) * (c.get("number") or 1), "ghz": c.get("boost") or c.get("frequency") or 0,
            "mbits": max(((t.get("bandwidth") or {}).get("level") or 0 for t in debits), default=0),
            "reseau": nom_debit(debits[0]) if debits else "",
            "disques": choix("storage", nom_disques), "memoires": choix("memory", lambda a: nom_memoire(ram[a], a)), "ramResume": resume_memoire(ram.values()),
            "url": f"https://eco.ovhcloud.com/fr/{segment}/{nom.lower()}/",
        })
    return sortie


def resumer_vps(cat):
    """Garde la dernière génération de VPS, quelle que soit son année."""
    ajouts = {a["planCode"]: a for a in cat["addons"]}
    produits = {p["name"]: p for p in cat["products"]}
    motif = re.compile(r"^vps-(\d{4})-model(\d+)(\.LZ)?$")
    trouves = [(m, p) for p in cat["plans"] if (m := motif.match(p["planCode"]))]
    annee = max((m[1] for m, _ in trouves), default="")
    sortie = []
    for m, p in trouves:
        if m[1] != annee:
            continue
        t = technique(p, produits)
        familles = {f["name"]: f for f in p["addonFamilies"]}

        def options(famille):
            return sorted(((ttc(mensuel(ajouts[a])), ajouts[a]["invoiceName"], a)
                           for a in familles.get(famille, {}).get("addons", []) if a in ajouts))

        sauvegardes = [{"code": a, "nom": "Premium" if "Premium" in n else "Standard", "prix": x, "defaut": i == 0}
                       for i, (x, n, a) in enumerate(options("automatedBackup"))]
        extras = [{"code": a, "nom": "Snapshot", "prix": x} for x, _, a in options("snapshot")]
        for x, n, a in options("additionalDisk"):
            taille = re.search(r"(\d+)GB", n)
            if taille and int(taille[1]) <= 1000:
                extras.append({"code": a, "nom": f"Disque en plus, {capacite(int(taille[1]))}", "prix": x})
        extras += [{"code": a, "nom": "Windows", "prix": x} for x, n, a in options("os") if "Windows" in n]
        disque = ((t.get("storage") or {}).get("disks") or [{}])[0]
        sortie.append({
            "id": p["planCode"], "nom": f"VPS-{m[2]}" + (" local" if m[3] else ""), "gamme": "vps",
            "prix": ttc(mensuel(p)), "installation": ttc(installation(p)),
            "cpu": f"{(t.get('cpu') or {}).get('cores', '?')} vCores partagés", "coeurs": "Fréquence non publiée",
            "nbCoeurs": (t.get("cpu") or {}).get("cores") or 0, "ghz": 0,
            "mbits": (t.get("bandwidth") or {}).get("level") or 0,
            "ramGo": (t.get("memory") or {}).get("size") or 0, "disqueGo": disque.get("capacity") or 0,
            "ram": f"{(t.get('memory') or {}).get('size', '?')} Go",
            "ramResume": f"{(t.get('memory') or {}).get('size', '?')} Go, fréquence non publiée",
            "disque": f"{capacite(disque.get('capacity', 0))} {disque.get('interface', '')}".strip(),
            "reseau": nom_debit(t), "sauvegardes": sauvegardes, "extras": extras,
            "url": "https://www.ovhcloud.com/fr/vps/",
        })
    return sortie


def etat_dispo(valeur):
    if valeur == "unavailable":
        return "out"
    if valeur == "comingSoon":
        return "soon"
    return "unk" if valeur in ("unknown", "", None) else "in"


def meilleur(etats):
    return min(etats, key=RANG.get, default="out")


def tailles(code):
    """Capacité brute en Go des disques durs et des SSD ou NVMe d'une option."""
    hdd = flash = 0
    for n, t, k in re.findall(r"(\d+)x(\d+)(nvme|ssd|sas|sa)", code):
        if k in ("sa", "sas"):
            hdd += int(n) * int(t)
        else:
            flash += int(n) * int(t)
    return hdd, flash


def configurations_eco(modele, dispos):
    """Toutes les paires mémoire et disques, avec leur prix et leur stock par lieu.

    Une paire absente du catalogue ne peut pas se commander : son stock devient « à vérifier ».
    """
    configs = {}

    def ajouter(mem, disque, prix, hors):
        ram = re.match(r"ram-(\d+)g", mem)
        hdd, flash = tailles(disque)
        configs[mem, disque] = {"mem": mem, "disque": disque, "ram": int(ram[1]) if ram else 0, "hdd": hdd,
                                "flash": flash, "prix": prix, "hors": hors, "lieux": {}}

    for m in modele["memoires"]:
        for d in modele["disques"]:
            ajouter(m["code"], d["code"], round(modele["prix"] + m["prix"] + d["prix"], 2), False)
    for d in dispos:
        cle = (code_commun(d.get("memory") or ""), code_commun(d.get("storage") or ""))
        lieux = {ville(x["datacenter"]): etat_dispo(x["availability"]) for x in d["datacenters"]}
        lieux = {v: e for v, e in lieux.items() if v in NOM}
        if cle not in configs:
            lieux = {v: "ask" for v, e in lieux.items() if e == "in"}
            if not lieux:
                continue
            ajouter(*cle, None, True)
        configs[cle]["lieux"] = lieux
    return list(configs.values())


def configurations_vps(modele, lieux):
    sauvegarde = modele["sauvegardes"][0]["prix"] if modele["sauvegardes"] else 0
    return [{"mem": "", "disque": "", "ram": modele["ramGo"], "hdd": 0, "flash": modele["disqueGo"],
             "prix": round(modele["prix"] + sauvegarde, 2), "hors": False, "lieux": lieux}]


def filtrer(m, configs, f):
    """Ne garde que ce qui répond au filtre : stock, lieux et options sont recalculés dessus."""
    def assez(valeur, cle):
        return (valeur or 0) >= (f.get(cle) or 0)

    modele_ok = assez(m["nbCoeurs"], "coeurs") and assez(m["ghz"], "ghz") and assez(m["mbits"], "mbits")
    prix_max = f.get("prix") or 0
    voulus = set(f.get("lieux") or [])
    bonnes = [c for c in configs if modele_ok and assez(c["ram"], "ram") and assez(c["hdd"], "hdd") and assez(c["flash"], "flash")
              and (not prix_max or (c["prix"] or m["prix"]) <= prix_max)]
    if voulus:
        bonnes = [dict(c, lieux={v: e for v, e in c["lieux"].items() if v in voulus}) for c in bonnes]
        # Sans aucun lieu connu, le modèle reste visible : il est en rupture, pas exclu.
        if any(c["lieux"] for c in configs):
            bonnes = [c for c in bonnes if c["lieux"]]
    vendues = [c for c in bonnes if not c["hors"]]
    par_lieu = {}
    for c in bonnes:
        for v, e in c["lieux"].items():
            par_lieu.setdefault(v, []).append(e)
    m["lieux"] = {v: meilleur(e) for v, e in par_lieu.items()}
    m["correspond"] = bool(vendues)
    m["etat"] = meilleur(m["lieux"].values()) if vendues else "out"
    # Pour trier : le maximum possible parmi les configurations retenues.
    m["ramMax"] = max((c["ram"] for c in vendues), default=0)
    m["stockageMax"] = max((c["hdd"] + c["flash"] for c in vendues), default=0)
    dispo = [c for c in vendues if "in" in c["lieux"].values()]
    m["prixConfig"] = min((c["prix"] for c in dispo or vendues), default=m["prix"])
    for cle, champ in (("disques", "disque"), ("memoires", "mem")):
        for o in m.get(cle, []):
            siennes = [c for c in vendues if c[champ] == o["code"]]
            o["convient"] = bool(siennes)
            o["etat"] = meilleur(e for c in siennes or [c for c in configs if c[champ] == o["code"]] for e in c["lieux"].values())
    m["sites"] = [{"nom": NOM[c], "etat": m["lieux"][c]} for c in ORDRE if c in m["lieux"]]
    m["villes"] = [x["nom"] for x in m["sites"] if x["etat"] == "in"]
    return m


def stock_vps(reponse):
    lieux = {}
    for d in reponse.get("datacenters", []):
        v = ville(d.get("code") or d.get("datacenter") or "")
        if v in NOM:
            brut = d.get("linuxStatus") or d.get("status")
            lieux[v] = {"available": "in", "out-of-stock": "out"}.get(brut, "unk")
    return lieux


def relever(cache, maintenant, filtre):
    if cache.get("version") != VERSION:
        cache.clear()
        cache["version"] = VERSION
    for cle, age, chemin, resumer in (("eco", CATALOGUE_ECO, "eco", resumer_eco), ("vps", CATALOGUE_VPS, "vps", resumer_vps)):
        if maintenant - cache.get(cle, {}).get("date", 0) >= age:
            modeles = resumer(lire(f"/order/catalog/public/{chemin}?ovhSubsidiary=FR"))
            if not modeles:
                raise RuntimeError("Le catalogue d'OVHcloud est vide")
            cache[cle] = {"date": maintenant, "modeles": modeles}
    modeles = json.loads(json.dumps(cache["eco"]["modeles"] + cache["vps"]["modeles"]))

    def un(m):
        if m["gamme"] == "vps":
            r = lire(f"/vps/order/rule/datacenter?ovhSubsidiary=FR&planCode={m['id']}")
            return filtrer(m, configurations_vps(m, stock_vps(r)), filtre)
        r = lire(f"/dedicated/server/datacenter/availabilities?planCode={m['id']}")
        return filtrer(m, configurations_eco(m, r), filtre)

    with ThreadPoolExecutor(6) as groupe:
        return list(groupe.map(un, modeles))


def comparer(modeles, memoire, maintenant):
    """Marque les nouveautés et renvoie les alertes. Rien au tout premier passage."""
    premier = not memoire.get("vus")
    vus, etats, alertes = memoire.setdefault("vus", {}), memoire.setdefault("etats", {}), memoire.setdefault("alertes", {})
    evenements = []
    for m in modeles:
        nouveau = m["id"] not in vus
        if nouveau:
            vus[m["id"]] = 0 if premier else maintenant
        m["nouveau"] = maintenant - vus[m["id"]] < NOUVEAU
        revient = m["etat"] == "in" and etats.get(m["id"]) != "in"
        etats[m["id"]] = m["etat"]
        if premier:
            continue
        if nouveau:
            evenements.append({"type": "nouveau", "id": m["id"]})
            if m["etat"] == "in":
                alertes[m["id"]] = maintenant
        elif revient and maintenant - alertes.get(m["id"], 0) >= REPOS_ALERTE:
            evenements.append({"type": "stock", "id": m["id"]})
            alertes[m["id"]] = maintenant
    return evenements


def ecrire(chemin, contenu):
    provisoire = chemin.with_suffix(".tmp")
    provisoire.write_text(json.dumps(contenu, ensure_ascii=False))
    provisoire.replace(chemin)


def main():
    filtre = json.loads(sys.argv[1]) if len(sys.argv) > 1 else {}
    base = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "ovh-stock-widget"
    base.mkdir(parents=True, exist_ok=True)
    fichier = base / "etat.json"
    with open(base / "verrou", "w") as verrou:
        fcntl.flock(verrou, fcntl.LOCK_EX)
        try:
            memoire = json.loads(fichier.read_text())
        except (OSError, ValueError):
            memoire = {}
        maintenant = int(time.time())
        resultat = {"erreur": "", "evenements": []}
        try:
            modeles = relever(memoire.setdefault("cache", {}), maintenant, filtre)
            resultat["evenements"] = comparer(modeles, memoire, maintenant)
            memoire["dernier"] = {"date": maintenant, "modeles": modeles}
        except Exception as e:
            resultat["erreur"] = str(e) or type(e).__name__
        resultat.update(memoire.get("dernier") or {"date": 0, "modeles": []})
        ecrire(fichier, memoire)
    json.dump(resultat, sys.stdout, ensure_ascii=False)


if __name__ == "__main__":
    main()
