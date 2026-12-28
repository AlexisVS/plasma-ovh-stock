# Stock OVHcloud, widget Plasma 6

Montre tous les Kimsufi, VPS (dernière génération) et So you Start vendus en Europe, leur stock par
datacenter, leurs specs et leurs options. Prévient quand un modèle revient en stock ou quand un nouveau
modèle apparaît dans le catalogue. Il ne commande rien et n'utilise aucun compte.

- `package/contents/code/stock.py` : lit l'API publique d'OVHcloud (stock à chaque passage, catalogue
  Kimsufi toutes les 5 minutes, catalogue VPS toutes les 30) et écrit un résumé JSON.
- `package/contents/ui/` : l'interface. `design/` : les maquettes.
- État gardé dans `~/.local/state/ovh-stock-widget/`.

    python3 tests/test_stock.py                      # tests
    kpackagetool6 -t Plasma/Applet -i package        # installer
    kpackagetool6 -t Plasma/Applet -u package        # mettre à jour, puis relancer plasmashell
    kpackagetool6 -t Plasma/Applet -r io.github.alexisvs.ovhstock   # retirer

Filtres (réglages du widget) : prix options comprises, cœurs, fréquence boost, mémoire, HDD, SSD ou NVMe, bande
passante, lieux. Ils jugent chaque paire mémoire et disques, et commandent aussi les alertes de retour en stock.
Un nouveau modèle est toujours annoncé, même hors filtres.

États : en stock (coche verte) ; à vérifier (« ? » orange : du stock est annoncé pour une configuration
absente du catalogue) ; non communiqué (« ? » gris) ; rupture (tiret). Prix TTC à 21 %.
