# Graphiques descriptifs des taux d'AVC en 2023

fichier <- "data/processed/resume_taux_2023.csv"
if (!file.exists(fichier)) {
  stop("Lancer d'abord les scripts 04_preparation.R et 05_statistiques.R")
}

resume <- read.csv(fichier, stringsAsFactors = FALSE)
ages <- c("18-44 ans", "45-64 ans", "65-74 ans",
          "75-84 ans", "85 ans et plus")
sexes <- c("Femmes", "Hommes")
types <- c("ischemique", "hemorragique")

if (anyNA(resume$mediane) || any(resume$mediane < 0)) {
  stop("Taux medians manquants ou invalides.")
}

dir.create("figures", showWarnings = FALSE)

for (type in types) {
  donnees <- resume[resume$type_avc == type, ]
  medianes <- matrix(NA_real_, nrow = length(ages), ncol = length(sexes),
                     dimnames = list(ages, sexes))

  for (sexe in sexes) {
    lignes <- donnees[donnees$sexe == sexe, ]
    if (nrow(lignes) != length(ages) ||
        anyDuplicated(lignes$age) ||
        !setequal(lignes$age, ages)) {
      stop(paste("Groupes manquants pour", type, sexe))
    }
    medianes[, sexe] <- lignes$mediane[match(ages, lignes$age)]
  }

  destination <- paste0("figures/avc_", type, "_2023.png")
  png(destination, width = 1100, height = 670, res = 130)
  par(mar = c(6.8, 6.7, 3.7, 1.5))

  x <- seq_along(ages)
  ymax <- max(medianes) * 1.12
  plot(x, medianes[, "Femmes"], type = "n", xaxt = "n",
       xlim = c(0.8, 5.2), ylim = c(0, ymax),
       xlab = "Tranche d'age (ans)",
       ylab = "Mediane des taux departementaux (pour 100 000)",
       main = paste("AVC", type, "- 2023"))
  axis(1, at = x, labels = c("18-44", "45-64", "65-74", "75-84", "85+"))
  abline(h = pretty(c(0, ymax)), col = "grey90")

  lines(x, medianes[, "Femmes"], type = "b", pch = 16,
        col = "#2374AB", lwd = 2)
  lines(x, medianes[, "Hommes"], type = "b", pch = 17,
        col = "#BD5546", lwd = 2)

  legend("topleft", legend = sexes,
         col = c("#2374AB", "#BD5546"),
         pch = c(16, 17), lty = 1, lwd = 2, bty = "n")
  mtext("Mediane des departements disposant de donnees pour chaque groupe.",
        side = 1, line = 4.6, cex = 0.7)
  mtext("Source : Sante publique France. Ces medianes ne sont pas des taux nationaux.",
        side = 1, line = 5.5, cex = 0.7)
  dev.off()

  if (!file.exists(destination) || file.info(destination)$size < 5000) {
    stop(paste("Graphique non cree :", destination))
  }
  cat("Graphique cree :", destination, "\n")
}
