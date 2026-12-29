import sys, unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parents[1] / "package/contents/code"))
import stock


def modele(i, etat): return {"id": i, "etat": etat}
def dispo(disque, **dc): return {"memory": "ram-32g", "storage": disque, "datacenters": [{"datacenter": k, "availability": v} for k, v in dc.items()]}


class Test(unittest.TestCase):
    def test_premier_passage_muet_puis_nouveau_et_retour(self):
        mem = {}
        self.assertEqual(stock.comparer([modele("a", "in"), modele("b", "out")], mem, 10**6), [])
        e = stock.comparer([modele("a", "in"), modele("b", "in"), modele("c", "out")], mem, 10**6 + 60)
        self.assertEqual([(x["type"], x["id"]) for x in e], [("stock", "b"), ("nouveau", "c")])

    def test_pas_de_rafale_si_le_stock_clignote(self):
        mem = {}
        t = 10**6
        stock.comparer([modele("a", "out")], mem, t)
        self.assertEqual(len(stock.comparer([modele("a", "in")], mem, t + 60)), 1)
        stock.comparer([modele("a", "out")], mem, t + 120)
        self.assertEqual(stock.comparer([modele("a", "in")], mem, t + 180), [])
        stock.comparer([modele("a", "out")], mem, t + 240)
        self.assertEqual(len(stock.comparer([modele("a", "in")], mem, t + 4000)), 1)

    def test_nouveau_modele_puis_mise_en_stock(self):
        mem = {}
        t = 10**6
        stock.comparer([modele("a", "out")], mem, t)
        m = [modele("a", "out"), modele("n", "out")]
        self.assertEqual(stock.comparer(m, mem, t + 60)[0]["type"], "nouveau")
        self.assertTrue(m[1]["nouveau"]); self.assertFalse(m[0]["nouveau"])

    def test_nouveau_puis_stock_dans_la_foulee(self):
        mem = {}
        t = 10**6
        stock.comparer([modele("a", "out")], mem, t)
        stock.comparer([modele("n", "out")], mem, t + 60)
        self.assertEqual(stock.comparer([modele("n", "in")], mem, t + 120), [{"type": "stock", "id": "n"}])

    def serveur(self):
        return {"prix": 20, "nbCoeurs": 4, "ghz": 3.8, "mbits": 500,
                "memoires": [{"code": "ram-32g", "prix": 0}, {"code": "ram-64g", "prix": 10}],
                "disques": [{"code": "softraid-2x2000sa", "prix": 0}, {"code": "softraid-3x4000sa", "prix": 10}, {"code": "softraid-2x500nvme", "prix": 0}]}

    def passer(self, dispos, **f):
        m = self.serveur()
        return stock.filtrer(m, stock.configurations_eco(m, dispos), f)

    def test_config_hors_catalogue_a_verifier(self):
        m = self.passer([dispo("softraid-2x4000sa", rbx="1H-low"), dispo("softraid-2x2000sa", rbx="unavailable", gra="72H", sbg="unknown", bhs="1H-low")])
        self.assertEqual(m["lieux"], {"rbx": "ask", "gra": "in", "sbg": "unk"})
        self.assertEqual(m["disques"][0]["etat"], "in")

    def test_filtre_sur_les_options(self):
        d = [dispo("softraid-2x2000sa", rbx="1H-low"), dispo("softraid-3x4000sa", rbx="unavailable")]
        self.assertEqual(self.passer(d)["etat"], "in")
        m = self.passer(d, hdd=8000)
        self.assertEqual((m["correspond"], m["etat"], m["prixConfig"]), (True, "out", 30))
        self.assertEqual([o["convient"] for o in m["disques"]], [False, True, False])

    def test_maximums_pour_le_tri(self):
        m = self.passer([])
        self.assertEqual((m["ramMax"], m["stockageMax"]), (64, 12000))
        self.assertEqual(self.passer([], prix=20)["ramMax"], 32)

    def test_filtre_prix_options_comprises(self):
        self.assertTrue(self.passer([], hdd=8000, prix=30)["correspond"])
        self.assertFalse(self.passer([], hdd=8000, prix=29)["correspond"])
        self.assertFalse(self.passer([], hdd=8000, ram=64, prix=30)["correspond"])

    def test_filtre_processeur_et_reseau(self):
        self.assertTrue(self.passer([], coeurs=4, ghz=3.8, mbits=500)["correspond"])
        for f in ({"coeurs": 6}, {"ghz": 4}, {"mbits": 1000}, {"flash": 2000}):
            self.assertFalse(self.passer([], **f)["correspond"], f)

    def test_filtre_lieux(self):
        d = [dispo("softraid-2x2000sa", rbx="unavailable", waw="1H-low")]
        self.assertEqual(self.passer(d)["etat"], "in")
        self.assertEqual(self.passer(d, lieux=["rbx"])["etat"], "out")
        self.assertFalse(self.passer(d, lieux=["mil"])["correspond"])

    def test_noms(self):
        self.assertEqual(stock.nom_disques("hybridsoftraid-4x4000sa-1x500nvme-x"), "4 × 4 To HDD + 1 × 500 Go NVMe")
        self.assertEqual(stock.nom_disques("softraid-2x1200nvme"), "2 × 1,2 To NVMe")
        t = lambda n, f: {"size": n, "ramType": "DDR4", "ecc": True, "frequency": f}
        self.assertEqual(stock.nom_memoire(t(64, 2400), ""), "64 Go DDR4 ECC, 2400 MHz")
        self.assertEqual(stock.resume_memoire([t(256, 2400), t(64, 2133)]), "64 ou 256 Go DDR4 ECC, 2133 ou 2400 MHz")
        self.assertEqual(stock.nom_memoire({}, "ram-16g-24skstor01"), "16 Go")

    def test_codes_du_catalogue_et_du_stock(self):
        for a, b in (("ram-32g-ecc-2133-24sk20", "ram-32g-ecc-2133"), ("softraid-2x4000sa-24sk50-v1", "softraid-2x4000sa"),
                     ("softraid-2x960nvme-26sk50a-v1", "softraid-2x960nvme"), ("ram-96g-ecc-2400-24sys", "ram-96g-ecc-2400"),
                     ("hybridsoftraid-4x4000sa-1x500nvme-24skstor01-v1", "hybridsoftraid-4x4000sa-1x500nvme")):
            self.assertEqual(stock.code_commun(a), b)


unittest.main()
