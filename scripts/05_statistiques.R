# Resume des taux d'incidence hospitaliere en 2023
# Statistiques calculees separement par age, sexe et type d'AVC.

fichier <- "data/processed/avc_adultes.csv"
if (!file.exists(fichier)) {
  stop("Fichier absent : lancer d'abord scripts/04_preparation.R")
}

avc <- read.csv(fichier, stringsAsFactors = FALSE,
                colClasses = c(dep = "character"))

annee_etudiee <- 2023
donnees <- avc[avc$annee == annee_etudiee, ]

if (nrow(donnees) == 0 || any(is.na(donnees$taux_incidence))) {
  stop("Les donnees de 2023 sont absentes ou incompletes.")
}

groupes <- split(donnees,
                 list(donnees$cage6, donnees$sexe, donnees$type_avc),
                 drop = TRUE)

resume <- do.call(rbind, lapply(groupes, function(g) {
  taux <- g$taux_incidence
  data.frame(
    age = g$cage6[1],
    sexe = g$sexe[1],
    type_avc = g$type_avc[1],
    nb_departements = length(unique(g$dep)),
    minimum = min(taux),
    q1 = unname(quantile(taux, 0.25)),
    mediane = median(taux),
    q3 = unname(quantile(taux, 0.75)),
    maximum = max(taux)
  )
}))

rownames(resume) <- NULL
resume <- resume[order(resume$age, resume$sexe, resume$type_avc), ]

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
write.csv(resume, "data/processed/resume_taux_2023.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

cat("Annee :", annee_etudiee, "\n")
cat("Groupes compares :", nrow(resume), "\n")
cat("Unite : hospitalisations pour 100 000 habitants du groupe\n")
cat("Statistiques descriptives des taux departementaux :\n")
print(resume, row.names = FALSE, digits = 2)
cat("\nLes medianes de departements ne sont pas des taux nationaux.\n")
