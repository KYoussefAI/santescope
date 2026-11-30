# Exploration des taux standardises departementaux des AVC, 2021-2023

fichier <- "data/taux_standardises_dep.csv"

if (!file.exists(fichier)) {
  stop("Fichier introuvable : data/taux_standardises_dep.csv")
}

taux <- read.csv(fichier, sep = ";", stringsAsFactors = FALSE,
                 colClasses = c(num_dep = "character"),
                 fileEncoding = "UTF-8")

colonnes <- c("patho", "type_indic", "libgeo", "reglib",
              "valeur", "num_dep")
if (!all(colonnes %in% names(taux))) {
  stop("Colonnes attendues absentes du fichier.")
}

# Garder l'incidence hospitaliere des AVC, moyenne 2021-2023.
avc <- taux[
  taux$patho == "Accidents vasculaires cérébraux" &
  taux$type_indic == "Incidence pour 100 000 habitants : Moyenne 2021-2023",
  c("num_dep", "libgeo", "reglib", "valeur")
]

if (nrow(avc) == 0) {
  stop("Aucun taux d'incidence des AVC trouve.")
}
if (anyNA(avc) || any(avc$num_dep == "") ||
    !is.numeric(avc$valeur) ||
    any(!is.finite(avc$valeur)) || any(avc$valeur < 0)) {
  stop("Valeurs manquantes ou invalides dans les taux retenus.")
}
if (anyDuplicated(avc$num_dep)) {
  stop("Un departement apparait plusieurs fois.")
}

names(avc)[names(avc) == "valeur"] <- "taux_standardise"
avc <- avc[order(avc$num_dep), ]
rownames(avc) <- NULL

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
write.csv(avc, "data/processed/avc_taux_standardises_2021_2023.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

cat("Departements avec un taux :", nrow(avc), "\n")
cat("Mayotte (976) presente :", "976" %in% avc$num_dep, "\n")
cat("Taux minimum :", round(min(avc$taux_standardise), 2), "\n")
cat("Taux median :", round(median(avc$taux_standardise), 2), "\n")
cat("Taux maximum :", round(max(avc$taux_standardise), 2), "\n")
cat("Fichier prepare : data/processed/avc_taux_standardises_2021_2023.csv\n")
cat("Ces taux standardises ne sont pas les taux annuels par age et sexe.\n")
