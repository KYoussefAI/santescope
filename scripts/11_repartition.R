# Repartition des taux d'incidence hospitaliere standardises des AVC
# Departements francais, moyenne 2021-2023

fichier <- "data/processed/avc_taux_standardises_2021_2023.csv"
if (!file.exists(fichier)) {
  stop("Lancer d'abord scripts/07_taux_standardises.R")
}

avc <- read.csv(fichier, stringsAsFactors = FALSE,
                colClasses = c(num_dep = "character"))
colonnes <- c("num_dep", "libgeo", "reglib", "taux_standardise")
if (!all(colonnes %in% names(avc)) || nrow(avc) == 0) {
  stop("Colonnes ou taux departementaux manquants.")
}
if (anyNA(avc[colonnes]) || anyDuplicated(avc$num_dep) ||
    any(!is.finite(avc$taux_standardise)) ||
    any(avc$taux_standardise < 0)) {
  stop("Codes ou taux departementaux invalides.")
}

outre_mer <- c("971", "972", "973", "974")
if (!all(outre_mer %in% avc$num_dep) || "976" %in% avc$num_dep) {
  stop("Verifier la couverture des departements d'outre-mer.")
}

avc$zone <- ifelse(avc$num_dep %in% outre_mer, "Outre-mer", "Metropole")
avc <- avc[order(avc$taux_standardise, avc$num_dep), ]
avc$rang <- seq_len(nrow(avc))
rownames(avc) <- NULL

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
write.csv(avc, "data/processed/classement_avc_2021_2023.csv",
          row.names = FALSE, fileEncoding = "UTF-8")

q <- quantile(avc$taux_standardise, c(0.25, 0.5, 0.75))
cat("Departements etudies :", nrow(avc), "\n")
cat("Metropole :", sum(avc$zone == "Metropole"), "\n")
cat("Outre-mer :", sum(avc$zone == "Outre-mer"), "\n")
cat("Q1, mediane, Q3 :", paste(round(q, 2), collapse = " / "), "\n")
cat("Taux minimum :", avc$libgeo[1],
    "(", round(avc$taux_standardise[1], 2), ")\n")
cat("Taux maximum :", avc$libgeo[nrow(avc)],
    "(", round(avc$taux_standardise[nrow(avc)], 2), ")\n")

dir.create("figures", showWarnings = FALSE)
destination <- "figures/repartition_taux_standardises_2021_2023.png"

png(destination, width = 1240, height = 760, res = 130)
par(mar = c(6.8, 6.4, 4.1, 1.4))
couleurs <- ifelse(avc$zone == "Outre-mer", "#B95345", "#2773A5")
bas <- floor(min(avc$taux_standardise) / 10) * 10 - 10
haut <- ceiling(max(avc$taux_standardise) / 10) * 10 + 10

plot(avc$rang, avc$taux_standardise, type = "n",
     xlim = c(1, nrow(avc)), ylim = c(bas, haut),
     xlab = "Departements classes par taux croissant",
     ylab = "Taux standardise pour 100 000 habitants",
     main = "Incidence hospitaliere des AVC - 2021-2023")
abline(h = pretty(c(bas, haut)), col = "grey92")
abline(h = median(avc$taux_standardise), col = "#555555",
       lty = 2, lwd = 1.5)
points(avc$rang, avc$taux_standardise,
       col = couleurs, pch = 19, cex = 0.93)
legend("topleft",
       legend = c("Metropole", "Outre-mer", "Mediane departementale"),
       col = c("#2773A5", "#B95345", "#555555"),
       pch = c(19, 19, NA), lty = c(0, 0, 2),
       lwd = c(0, 0, 1.5), bty = "n")
mtext("Chaque point represente un departement ; les departements ont le meme poids.",
      side = 1, line = 4.6, cex = 0.8)
mtext("Source : Sante publique France. Mayotte sans donnees ; aucune conclusion causale.",
      side = 1, line = 5.5, cex = 0.77)
dev.off()

if (!file.exists(destination) || file.info(destination)$size < 10000) {
  stop("Le graphique n'a pas ete cree correctement.")
}
cat("Graphique cree :", destination, "\n")
cat("Le classement ne correspond pas a un taux national.\n")
