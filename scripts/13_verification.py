# Controle final des figures, des donnees de carte et du rapport

import csv
import struct
from pathlib import Path

figures = [
    "carte_avc_2021_2023.png",
    "repartition_taux_standardises_2021_2023.png",
    "avc_ischemique_2023.png",
    "avc_hemorragique_2023.png",
    "evolution_nord_ischemique_2015_2023.png",
    "evolution_nord_hemorragique_2015_2023.png",
]
texte = Path("rapport/rapport.tex").read_text(encoding="utf-8")

for nom in figures:
    chemin = Path("figures") / nom
    if str(chemin) not in texte:
        raise ValueError("Figure absente du rapport : " + nom)
    if not chemin.exists() or chemin.stat().st_size < 10000:
        raise ValueError("Figure manquante ou trop petite : " + nom)
    with chemin.open("rb") as f:
        debut = f.read(24)
    if len(debut) != 24 or debut[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("Format PNG invalide : " + nom)
    largeur, hauteur = struct.unpack(">II", debut[16:24])
    if min(largeur, hauteur) < 300:
        raise ValueError("Dimensions insuffisantes : " + nom)
    print("Figure OK :", nom, largeur, "x", hauteur)

tableau = Path("data/processed/avc_jointure_departements.csv")
with tableau.open(encoding="utf-8", newline="") as f:
    lignes = list(csv.DictReader(f))

codes = [ligne["num_dep"] for ligne in lignes]
manquants = [ligne["num_dep"] for ligne in lignes
             if ligne["taux_disponible"] != "oui"]
if (len(lignes) != 101 or len(codes) != len(set(codes))
        or manquants != ["976"]
        or sum(ligne["taux_disponible"] == "oui" for ligne in lignes) != 100):
    raise ValueError("La correspondance des departements doit etre reverifiee.")
print("Correspondance des departements : 100 taux, Mayotte non disponible.")

pdf = Path("rapport/rapport.pdf")
if not pdf.exists() or pdf.stat().st_size < 100000:
    raise ValueError("Rapport PDF absent ou incomplet.")
with pdf.open("rb") as f:
    if f.read(4) != b"%PDF":
        raise ValueError("En-tete PDF invalide.")
print("Rapport PDF OK :", pdf, pdf.stat().st_size, "octets")
