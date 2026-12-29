<div align="center">

# Stock OVHcloud

**Un widget KDE Plasma 6 qui te prévient quand un Kimsufi, un VPS ou un So you Start revient en stock.**

[![Version](https://img.shields.io/github/v/release/AlexisVS/plasma-ovh-stock?label=version&color=1d99f3)](https://github.com/AlexisVS/plasma-ovh-stock/releases/latest)
![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-1d99f3?logo=kde&logoColor=white)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-27ae60)](LICENSE)

[Installer](#installer) &nbsp;|&nbsp; [Filtres](#ne-garder-que-ce-qui-tintéresse) &nbsp;|&nbsp; [Alertes](#être-prévenu) &nbsp;|&nbsp; [English](#english)

<img src="captures/liste.png" width="608" alt="La liste des serveurs, avec processeur, mémoire, disques, réseau, lieux et stock de chacun">

</div>

Les petits serveurs d'OVHcloud partent vite. Ce widget lit leur stock en Europe toutes les minutes, affiche tout
au même endroit et envoie une notification dès qu'il se passe quelque chose. Il n'a besoin d'aucun compte.

## Installer

Il faut KDE Plasma 6 et Python 3, déjà présent sur la plupart des distributions.

```sh
curl -LO https://github.com/AlexisVS/plasma-ovh-stock/releases/latest/download/ovh-stock.plasmoid
kpackagetool6 -t Plasma/Applet -i ovh-stock.plasmoid
```

Ensuite, clic droit sur le bureau ou la barre des tâches, **Ajouter ou gérer des composants graphiques**, cherche
**Stock OVHcloud** et glisse-le où tu veux.

<details>
<summary><b>Mettre à jour ou désinstaller</b></summary>

Pour mettre à jour, retélécharge le fichier avec la commande `curl` ci-dessus, puis :

```sh
kpackagetool6 -t Plasma/Applet -u ovh-stock.plasmoid
systemctl --user restart plasma-plasmashell.service
```

Pour désinstaller :

```sh
kpackagetool6 -t Plasma/Applet -r io.github.alexisvs.ovhstock
```

</details>

## Tout voir d'un coup d'œil

Chaque serveur montre son processeur avec la fréquence boost, sa mémoire, ses options de disques, sa bande
passante, ses lieux et son prix. Les serveurs disponibles passent en haut de la liste, ou tu choisis l'ordre : prix
croissant ou décroissant, fréquence boost, cœurs, mémoire, stockage, bande passante.

| Dans le widget | Ce que ça veut dire |
|---|---|
| ✓ **En stock** | Une configuration du catalogue est disponible |
| ? **À vérifier** | Du stock est annoncé, mais pour une configuration absente du catalogue |
| ? **Non communiqué** | OVHcloud répond « unknown » : ni oui, ni non |
| − **Rupture** | Rien de disponible en Europe |

Un clic sur un serveur ouvre sa fiche : le stock de chaque option, son supplément, et le total qui suit tes choix.

<div align="center">
<img src="captures/fiche.png" width="608" alt="La fiche du KS-5, avec ses options de disques et de mémoire, leur stock et le prix total">
</div>

## Ne garder que ce qui t'intéresse

L'entonnoir ouvre les filtres : prix **options comprises**, cœurs, fréquence boost, mémoire, disques durs, SSD ou
NVMe, bande passante et lieux. Le widget juge chaque configuration, pas seulement le modèle de base.

<table>
<tr>
<th>Tes critères</th>
<th>Le résultat</th>
</tr>
<tr>
<td valign="top"><img src="captures/filtres.png" width="340" alt="Les filtres : 50 € au plus, 16 Go de mémoire, 8 To de disques durs, 500 Mbit/s, à Roubaix ou Gravelines"></td>
<td valign="top"><img src="captures/liste-filtree.png" width="470" alt="La liste filtrée : 8 modèles sur 31, avec le prix de la configuration qui convient"></td>
</tr>
</table>

Ici, le KS-5 passe de 21,77 € à 32,66 € : c'est le prix avec les 3 × 4 To demandés.

## Être prévenu

- **Un serveur revient en stock** : seulement s'il correspond à tes filtres.
- **Un nouveau modèle sort** : toujours annoncé pour les gammes suivies, même hors filtres.

La notification reste à l'écran jusqu'à ce que tu la fermes. Dans les réglages, tu choisis les gammes suivies et la
fréquence de vérification ; la cloche d'une fiche coupe les alertes d'un modèle. Le widget surveille tant que ta
session est ouverte.

## Bon à savoir

- **Vie privée** : aucun compte, aucune commande, aucune statistique. Il lit seulement l'API publique d'OVHcloud.
- **Prix** : catalogue français avec 21 % de TVA (Belgique). Pour un autre taux, change `TVA` dans
  `package/contents/code/stock.py`.
- **Lieux** : rangés du plus proche au plus loin de Bruxelles.
- **Disques** : les capacités sont comptées avant RAID.
- **VPS** : OVHcloud ne publie pas la fréquence de leurs processeurs. Un minimum de fréquence les écarte donc.

## Développer

```sh
git clone https://github.com/AlexisVS/plasma-ovh-stock.git
cd plasma-ovh-stock
python3 tests/test_stock.py
kpackagetool6 -t Plasma/Applet -i package
```

`package/contents/code/stock.py` lit l'API et écrit un résumé JSON, `package/contents/ui/` l'affiche. Les maquettes
sont dans `design/`. Le dépôt n'accepte ni ticket ni pull request, mais tu peux en faire ta propre version.

## English

A KDE Plasma 6 widget that watches OVHcloud Kimsufi, VPS and So you Start stock in Europe. It shows CPU, memory,
disks, bandwidth, locations and price for every server, filters them by configuration, and notifies you when one is
back in stock or a new model appears. No account needed. The interface is in French, and prices include 21% Belgian
VAT. To install it, run the two commands in [Installer](#installer), then add **Stock OVHcloud** from the Plasma
widget list.

---

Projet indépendant, sans lien avec OVHcloud. Licence [MIT](LICENSE).
