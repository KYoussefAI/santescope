# Verification des codes departementaux entre le fond de carte et les taux d'AVC

import csv
import json
import shutil
import zipfile
from pathlib import Path
from urllib.request import urlopen

racine = Path("data")
fichier_taux = racine / "processed" / "avc_taux_standardises_2021_2023.csv"
archive = racine / "raw" / "departements_2024.zip"
resultat = racine / "processed" / "avc_jointure_departements.csv"

source = (
    "https://services.sandre.eaufrance.fr/telechargement/geo/COM/"
    "Departement/2024/Departement2024_FRA-geojson.zip"
)

if not fichier_taux.exists():
    raise FileNotFoundError("Lancer d'abord scripts/07_taux_standardises.R")

archive.parent.mkdir(parents=True, exist_ok=True)
print("Telechargement des limites departementales 2024...", flush=True)
with urlopen(source, timeout=180) as reponse, archive.open("wb") as sortie:
    shutil.copyfileobj(reponse, sortie)

with zipfile.ZipFile(archive) as z:
    noms = [nom for nom in z.namelist() if nom.lower().endswith(".geojson")]
    if len(noms) != 1:
        raise ValueError("Un seul fichier GeoJSON attendu dans l'archive.")
    with z.open(noms[0]) as entree:
        geo = json.load(entree)

if geo.get("type") != "FeatureCollection":
    raise ValueError("Le fond de carte n'est pas un GeoJSON valide.")

formes = geo.get("features", [])
codes = []
for forme in formes:
    code = str((forme.get("properties") or {}).get("CdDepartement", "")).strip()
    geometrie = forme.get("geometry") or {}
    if not code or not geometrie.get("coordinates"):
        raise ValueError("Code departemental ou geometrie manquante.")
    codes.append(code)

if not formes or len(codes) != len(set(codes)):
    raise ValueError("Fond de carte vide ou codes departementaux repetes.")

with fichier_taux.open(encoding="utf-8-sig", newline="") as entree:
    lignes = list(csv.DictReader(entree))

if not lignes:
    raise ValueError("Aucun taux standardise trouve.")

taux = {}
for ligne in lignes:
    code = ligne["num_dep"].strip()
    if code in taux:
        raise ValueError("Code departemental repete dans les taux : " + code)
    taux[code] = ligne

codes_geographiques = set(codes)
sans_geometrie = sorted(set(taux) - codes_geographiques)
sans_taux = sorted(codes_geographiques - set(taux))

if sans_geometrie:
    raise ValueError("Departements sans geometrie : " + ", ".join(sans_geometrie))

resultat.parent.mkdir(parents=True, exist_ok=True)
with resultat.open("w", encoding="utf-8", newline="") as sortie:
    colonnes = ["num_dep", "libgeo", "taux_standardise", "taux_disponible"]
    writer = csv.DictWriter(sortie, fieldnames=colonnes)
    writer.writeheader()
    for code in sorted(codes_geographiques):
        ligne = taux.get(code)
        writer.writerow({
            "num_dep": code,
            "libgeo": ligne["libgeo"] if ligne else "",
            "taux_standardise": ligne["taux_standardise"] if ligne else "",
            "taux_disponible": "oui" if ligne else "non"
        })

print("Departements du fond de carte :", len(codes_geographiques))
print("Departements avec un taux :", len(taux))
print("Departements sans geometrie :", sans_geometrie)
print("Departements sans taux :", sans_taux)
print("Codes de Corse presents :", "2A" in codes_geographiques and "2B" in codes_geographiques)
print("Tableau de correspondance :", resultat)
