# Evolution des taux d'incidence hospitaliere des AVC dans le Nord
# Comparaisons par tranche d'age, sexe et type d'AVC, sans additionner les taux.

fichier <- "data/processed/avc_adultes.csv"
if (!file.exists(fichier)) {
  stop("Lancer d'abord scripts/04_preparation.R")
}

avc <- read.csv(fichier, stringsAsFactors = FALSE,
                colClasses = c(dep = "character"))

annees <- 2015:2023
ages <- c("65-74 ans", "75-84 ans")
sexes <- c("Femmes", "Hommes")
types <- c("ischemique", "hemorragique")

nord <- avc[
  avc$dep == "59" &
  avc$annee %in% annees &
  avc$cage6 %in% ages &
  avc$sexe %in% sexes &
  avc$type_avc %in% types,
  c("annee", "dep", "libgeo", "sexe", "cage6",
    "type_avc", "n_hosp", "population", "taux_incidence")
]

# Verifier la presence de chaque annee pour chaque groupe avant de tracer.
attendus <- expand.grid(
  annee = annees, sexe = sexes, cage6 = ages, type_avc = types,
  stringsAsFactors = FALSE
)
cle <- function(d) {
  paste(d$annee, d$sexe, d$cage6, d$type_avc, sep = "_")
}
if (anyDuplicated(cle(nord)) ||
    !setequal(cle(nord), cle(attendus)) ||
    nrow(nord) != nrow(attendus)) {
  stop("Certaines combinaisons d'annee, age, sexe ou type d'AVC manquent.")
}
if (anyNA(nord) || any(nord$population <= 0) ||
    any(nord$n_hosp < 5) ||
    any(!is.finite(nord$taux_incidence))) {
  stop("Certaines valeurs necessitent une verification.")
}

nord <- nord[order(nord$type_avc, nord$sexe, nord$cage6, nord$annee), ]
rownames(nord) <- NULL

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
write.csv(nord, "data/processed/evolution_nord_2015_2023.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

dir.create("figures", showWarnings = FALSE)

for (type in types) {
  donnees <- nord[nord$type_avc == type, ]
  destination <- paste0("figures/evolution_nord_", type, "_2015_2023.png")

  png(destination, width = 1250, height = 650, res = 125)
  par(mfrow = c(1, 2), mar = c(4.5, 5, 4, 1.1),
      oma = c(2.6, 0, 0.7, 0))

  plafond <- max(donnees$taux_incidence) * 1.13
  for (sexe in sexes) {
    plot(annees, rep(0, length(annees)), type = "n",
         xlim = range(annees), ylim = c(0, plafond),
         xaxt = "n", xlab = "Annee",
         ylab = "Taux pour 100 000 habitants",
         main = paste("AVC", type, "-", sexe))
    axis(1, at = annees, labels = annees, cex.axis = 0.8)
    abline(h = pretty(c(0, plafond)), col = "grey90")

    for (i in seq_along(ages)) {
      g <- donnees[donnees$sexe == sexe & donnees$cage6 == ages[i], ]
      g <- g[order(g$annee), ]
      lines(g$annee, g$taux_incidence, type = "b", pch = 15 + i,
            col = c("#2773A5", "#B45442")[i], lwd = 2)
    }
    legend("topright", legend = ages,
           col = c("#2773A5", "#B45442"),
           lty = 1, pch = c(16, 17), lwd = 2, bty = "n")
  }

  mtext("Nord (59), 2015-2023 - comparaison descriptive de groupes distincts",
        side = 1, outer = TRUE, line = 0.5, cex = 0.85)
  mtext("Source : Sante publique France. Exemple local, non representatif de la France.",
        side = 1, outer = TRUE, line = 1.5, cex = 0.76)
  dev.off()

  if (!file.exists(destination) || file.info(destination)$size < 10000) {
    stop(paste("Graphique non cree :", destination))
  }
  cat("Graphique cree :", destination, "\n")
}

cat("Departement :", unique(nord$libgeo), "\n")
cat("Lignes retenues :", nrow(nord), "\n")
cat("Annees :", min(nord$annee), "-", max(nord$annee), "\n")
cat("Plus petit effectif observe :", min(nord$n_hosp), "\n")
cat("Les groupes sont compares separement ; aucun taux n'est additionne.\n")
