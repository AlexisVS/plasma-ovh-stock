# Stock OVHcloud, widget pour KDE Plasma 6

Voir d'un coup d'œil les Kimsufi, VPS et So you Start disponibles en Europe, et recevoir une notification dès
qu'un serveur revient en stock ou qu'un nouveau modèle sort.

*English: a KDE Plasma 6 widget that shows OVHcloud Kimsufi, VPS and So you Start stock in Europe and notifies
you when a server is back or a new model appears. The interface is in French. See the install commands below.*

![La liste des serveurs](captures/liste.png)

## Installer

Il faut KDE Plasma 6 et Python 3, déjà présent sur la plupart des distributions.

```sh
curl -LO https://github.com/AlexisVS/plasma-ovh-stock/releases/latest/download/ovh-stock.plasmoid
kpackagetool6 -t Plasma/Applet -i ovh-stock.plasmoid
```

Ensuite, clic droit sur le bureau ou la barre des tâches, « Ajouter ou gérer des composants graphiques »,
cherche **Stock OVHcloud** et glisse-le où tu veux.

**Mettre à jour** : retélécharge le fichier, puis

```sh
kpackagetool6 -t Plasma/Applet -u ovh-stock.plasmoid
systemctl --user restart plasma-plasmashell.service
```

**Désinstaller** :

```sh
kpackagetool6 -t Plasma/Applet -r io.github.alexisvs.ovhstock
```

## Ce qu'il fait

- Montre pour chaque serveur le processeur, la mémoire, les disques, la bande passante, les lieux et le prix.
- Lit le catalogue d'OVHcloud : un nouveau modèle apparaît tout seul.
- Vérifie le stock toutes les minutes (réglable), le catalogue Kimsufi et So you Start toutes les 5 minutes,
  celui des VPS toutes les 30.
- Filtre par prix (options comprises), cœurs, fréquence boost, mémoire, HDD, SSD ou NVMe, bande passante et lieux.
  Les filtres commandent aussi les alertes de retour en stock ; un nouveau modèle est toujours annoncé.

![Les filtres](captures/filtres.png)

| État | Sens |
|---|---|
| ✓ En stock | Une configuration du catalogue est disponible |
| ? À vérifier | Du stock est annoncé, mais pour une configuration absente du catalogue |
| Non communiqué | OVHcloud répond « unknown » |
| Rupture | Rien de disponible |

## Bon à savoir

- Il ne commande rien et n'utilise aucun compte : il lit seulement l'API publique d'OVHcloud.
- Il surveille tant que la session est ouverte.
- Les prix viennent du catalogue français, avec 21 % de TVA (Belgique). Pour un autre taux, change `TVA` dans
  `package/contents/code/stock.py`. Les lieux sont rangés du plus proche au plus loin de Bruxelles.
- La capacité des disques est comptée avant RAID.

## Développer

```sh
git clone https://github.com/AlexisVS/plasma-ovh-stock.git
cd plasma-ovh-stock
python3 tests/test_stock.py
kpackagetool6 -t Plasma/Applet -i package
```

`stock.py` lit l'API et écrit un résumé JSON, `package/contents/ui/` l'affiche. Les maquettes sont dans `design/`.
L'état est gardé dans `~/.local/state/ovh-stock-widget/`.

Projet indépendant, sans lien avec OVHcloud. Licence [MIT](LICENSE).
