# Bilan des resultats descriptifs des AVC

fichiers <- c(
  "data/processed/avc_taux_standardises_2021_2023.csv",
  "data/processed/resume_taux_2023.csv",
  "data/processed/evolution_nord_2015_2023.csv"
)
if (!all(file.exists(fichiers))) {
  stop("Lancer d'abord les scripts de preparation et d'analyse.")
}

taux <- read.csv(fichiers[1], stringsAsFactors = FALSE,
                 colClasses = c(num_dep = "character"))
resume <- read.csv(fichiers[2], stringsAsFactors = FALSE)
nord <- read.csv(fichiers[3], stringsAsFactors = FALSE,
                 colClasses = c(dep = "character"))

outre_mer <- c("971", "972", "973", "974")
codes <- taux$num_dep
if (nrow(taux) != 100 || anyDuplicated(codes) ||
    !all(outre_mer %in% codes) || "976" %in% codes ||
    anyNA(taux$taux_standardise)) {
  stop("La couverture territoriale doit etre reverifiee.")
}

valeurs <- taux$taux_standardise
quartiles <- unname(quantile(valeurs, c(0.25, 0.5, 0.75)))
extremes <- c(min(valeurs), max(valeurs))

# Ces valeurs servent de reperes pour les chiffres du compte rendu.
if (!identical(round(quartiles, 2), c(215.67, 224.43, 237.93)) ||
    !identical(round(extremes, 2), c(187.41, 383.76)) ||
    codes[which.min(valeurs)] != "2B" ||
    codes[which.max(valeurs)] != "974") {
  stop("Les chiffres du compte rendu doivent etre actualises.")
}

groupes <- paste(resume$age, resume$sexe, resume$type_avc, sep = "_")
if (nrow(resume) != 20 || anyDuplicated(groupes) ||
    anyNA(resume$mediane) || any(resume$nb_departements <= 0)) {
  stop("Verifier les 20 groupes de l'analyse de 2023.")
}

if (nrow(nord) != 72 || !identical(sort(unique(nord$annee)), 2015:2023) ||
    any(nord$dep != "59") || min(nord$n_hosp) != 85) {
  stop("Verifier les donnees de l'exemple du Nord.")
}

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
destination <- "data/processed/bilan_resultats.txt"

lignes <- c(
  "Bilan descriptif de l'incidence hospitaliere des AVC",
  "",
  "Taux standardises, moyenne 2021-2023 (pour 100 000 habitants)",
  paste("Departements :", nrow(taux)),
  paste("Metropole :", sum(!codes %in% outre_mer)),
  paste("Outre-mer :", sum(codes %in% outre_mer)),
  "Mayotte (976) : taux indisponible",
  paste("Q1 / Mediane / Q3 :", paste(round(quartiles, 2), collapse = " / ")),
  paste("Minimum : Haute-Corse (2B),", round(extremes[1], 2)),
  paste("Maximum : La Reunion (974),", round(extremes[2], 2)),
  "",
  paste("Analyse de 2023 : ", nrow(resume),
        " groupes age/sexe/type d'AVC", sep = ""),
  paste("Exemple du Nord : ", nrow(nord),
        " observations sur 2015-2023", sep = ""),
  "",
  "Les statistiques par departement ne sont pas des taux nationaux.",
  "L'absence de donnees ne correspond pas a une valeur nulle."
)
writeLines(lignes, destination, useBytes = TRUE)
cat(paste(lignes, collapse = "\n"), "\n")
cat("Bilan enregistre :", destination, "\n")
