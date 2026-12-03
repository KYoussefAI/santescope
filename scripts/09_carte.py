# Carte des taux d'incidence hospitaliere standardises des AVC, 2021-2023

import csv
import json
import math
import zipfile
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.collections import PolyCollection
from matplotlib.colors import Normalize
from matplotlib.cm import ScalarMappable

archive = Path("data/raw/departements_2024.zip")
tableau = Path("data/processed/avc_jointure_departements.csv")
destination = Path("figures/carte_avc_2021_2023.png")

if not archive.exists() or not tableau.exists():
    raise FileNotFoundError("Lancer d'abord scripts/08_geographie.py")

with tableau.open(encoding="utf-8", newline="") as fichier:
    lignes = list(csv.DictReader(fichier))

taux = {
    ligne["num_dep"]: float(ligne["taux_standardise"])
    for ligne in lignes if ligne["taux_disponible"] == "oui"
}
sans_taux = {
    ligne["num_dep"] for ligne in lignes if ligne["taux_disponible"] != "oui"
}

with zipfile.ZipFile(archive) as z:
    noms = [nom for nom in z.namelist() if nom.lower().endswith(".geojson")]
    if len(noms) != 1:
        raise ValueError("Le fond de carte est introuvable.")
    with z.open(noms[0]) as fichier:
        formes = json.load(fichier)["features"]

geometries = {
    str(f["properties"]["CdDepartement"]): f["geometry"]
    for f in formes
}
if len(geometries) != len(formes) or set(geometries) != set(taux) | sans_taux:
    raise ValueError("Les codes des departements ne correspondent pas.")
if not taux or any(not math.isfinite(v) or v < 0 for v in taux.values()):
    raise ValueError("Taux manquants ou invalides.")

# La geometrie est tres detaillee : on espace un peu les points pour l'affichage.
def contours(geo, pas):
    polygones = geo["coordinates"]
    if geo["type"] == "Polygon":
        polygones = [polygones]
    elif geo["type"] != "MultiPolygon":
        raise ValueError("Type de geometrie non pris en charge.")

    for polygone in polygones:
        anneau = polygone[0]  # Contour exterieur
        points = [anneau[0]]
        dernier = anneau[0]
        for point in anneau[1:-1]:
            if ((point[0] - dernier[0]) ** 2 +
                    (point[1] - dernier[1]) ** 2) >= pas ** 2:
                points.append(point)
                dernier = point
        if len(points) >= 3:
            points.append(points[0])
            yield points

minimum, maximum = min(taux.values()), max(taux.values())
norm = Normalize(vmin=minimum, vmax=maximum)
cmap = plt.get_cmap("YlOrRd")

fig = plt.figure(figsize=(14.6, 9), facecolor="white")
gs = fig.add_gridspec(3, 3, width_ratios=[4.4, 1.05, 1.05],
                      left=0.045, right=0.965, top=0.85, bottom=0.13,
                      wspace=0.23, hspace=0.43)
ax_france = fig.add_subplot(gs[:, 0])
territoires = ["971", "972", "973", "974", "976"]
noms = ["Guadeloupe", "Martinique", "Guyane", "La Reunion", "Mayotte"]
axes = {
    code: fig.add_subplot(gs[i // 2, i % 2 + 1])
    for i, code in enumerate(territoires)
}

def dessiner(ax, code, pas):
    geo = geometries[code]
    polygones = list(contours(geo, pas))
    if not polygones:
        raise ValueError("Aucun contour pour le departement " + code)

    manque = code in sans_taux
    couleur = "#c7ccd1" if manque else cmap(norm(taux[code]))
    collection = PolyCollection(polygones, facecolors=couleur,
                                edgecolors="#ffffff", linewidths=0.32,
                                antialiased=True, hatch="///" if manque else None)
    ax.add_collection(collection)
    return polygones

metropole = sorted(set(geometries) - set(territoires))
for code in metropole:
    dessiner(ax_france, code, 0.008)
ax_france.set_xlim(-5.5, 10)
ax_france.set_ylim(41, 51.5)
ax_france.set_aspect(1.4)
ax_france.axis("off")
ax_france.set_title("France metropolitaine", fontsize=14, pad=7)

for code, nom in zip(territoires, noms):
    ax = axes[code]
    polygones = dessiner(ax, code, 0.001)
    xx = [p[0] for pol in polygones for p in pol]
    yy = [p[1] for pol in polygones for p in pol]
    dx, dy = max(xx) - min(xx), max(yy) - min(yy)
    ax.set_xlim(min(xx) - dx * 0.12, max(xx) + dx * 0.12)
    ax.set_ylim(min(yy) - dy * 0.12, max(yy) + dy * 0.12)
    ax.set_aspect(1 / math.cos(math.radians(sum(yy) / len(yy))))
    ax.axis("off")
    ax.set_title(nom + (" (ND)" if code in sans_taux else ""),
                 fontsize=10, pad=5)

fig.suptitle("Incidence hospitaliere des AVC en France", fontsize=20,
             fontweight="bold", y=0.969)
fig.text(0.5, 0.917,
         "Taux standardises par departement, moyenne 2021-2023 (pour 100 000 habitants)",
         ha="center", fontsize=12)

echelle = fig.add_axes([0.135, 0.093, 0.52, 0.025])
barre = fig.colorbar(ScalarMappable(norm=norm, cmap=cmap),
                    cax=echelle, orientation="horizontal")
barre.set_label("Taux d'incidence hospitaliere standardise", fontsize=10)
fig.text(0.73, 0.093, "Gris hachure : donnees absentes",
         fontsize=9, va="center")
fig.text(0.5, 0.024,
         "Sources : Sante publique France (2021-2023) ; limites departementales Sandre (2024). "
         "Les encarts ultramarins ne sont pas a la meme echelle.",
         ha="center", fontsize=8.5, color="#555555")

destination.parent.mkdir(exist_ok=True)
fig.savefig(destination, dpi=155, facecolor="white")
plt.close(fig)

if not destination.exists() or destination.stat().st_size < 20000:
    raise RuntimeError("La carte n'a pas ete produite correctement.")
print("Departements cartographies :", len(taux))
print("Sans taux :", ", ".join(sorted(sans_taux)) or "aucun")
print("Carte creee :", destination, "(", destination.stat().st_size, "octets)")
