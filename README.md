# 📊 DashScope — Dashboard Statistique Interactif

> Application web interactive développée en R Shiny pour l'analyse, le nettoyage, la visualisation et l'exploration statistique de données.

![R](https://img.shields.io/badge/R-4.x-276DC3?logo=r)
![Shiny](https://img.shields.io/badge/Shiny-1.x-blue)
![License](https://img.shields.io/badge/License-MIT-green)
![Status](https://img.shields.io/badge/Status-Complet-brightgreen)

---

## 📌 Description

**DashScope** est une application Shiny qui permet à n'importe quel utilisateur — même sans connaissances en programmation — d'analyser une base de données CSV de façon complète et interactive.

Il suffit d'importer un fichier CSV pour obtenir automatiquement :
- Un aperçu structuré des données
- Une détection et un nettoyage des valeurs manquantes
- Des visualisations adaptées au type de variable
- Des statistiques descriptives complètes
- Une matrice de corrélation interactive
- Une régression linéaire avec interprétation automatique
- Des tests statistiques avec explication en langage naturel

---

## 🖥️ Aperçu des fonctionnalités

| Module | Fonctionnalité |
|--------|---------------|
| 🏠 Accueil | Présentation de l'application |
| 📂 Importation | Chargement de fichiers CSV |
| 🧹 Nettoyage | Détection et traitement des valeurs manquantes |
| 📈 Visualisation | Graphiques automatiques selon le type de variable |
| 🔍 Exploration | Statistiques descriptives + corrélations + régression |
| 🧪 Tests statistiques | t-test, chi², ANOVA, Wilcoxon |

---

## 📁 Structure du projet

```
DashScope/
│
├── app.R                  ← Code principal (UI + Server)
└── README.md
```

---

## 📦 Dépendances

### Packages R requis

```r
install.packages(c(
  "shiny",
  "shinydashboard",
  "DT",
  "ggplot2",
  "patchwork",
  "scales",
  "reshape2",
  "corrplot",
  "shinyjs",
  "plotly",
  "dplyr",
  "tidyr",
  "broom",
  "car"
))
```

| Package | Rôle |
|---------|------|
| `shiny` | Framework web interactif |
| `shinydashboard` | Interface dashboard |
| `DT` | Tableaux interactifs |
| `ggplot2` | Visualisations statiques |
| `plotly` | Visualisations interactives |
| `shinyjs` | Animations et interactions JS |
| `dplyr` / `tidyr` | Manipulation des données |
| `reshape2` | Transformation des données |
| `broom` | Résultats de modèles en tableau |
| `car` | Tests statistiques avancés |

---

## 🚀 Installation et lancement

### 1. Clone le repo

```bash
git clone https://github.com/eya-bouhmida/DashScope.git
cd DashScope
```

### 2. Ouvre R ou RStudio et installe les packages

```r
install.packages(c("shiny", "shinydashboard", "DT", "ggplot2", "patchwork",
                   "scales", "reshape2", "corrplot", "shinyjs", "plotly",
                   "dplyr", "tidyr", "broom", "car"))
```

### 3. Lance l'application

```r
shiny::runApp("app.R")
```

Ou directement depuis RStudio : ouvre `app.R` et clique sur **Run App**.

---

## 📂 Module 1 — Importation

- Chargement de fichiers **CSV** uniquement
- Aperçu des 10 premières lignes sous forme de tableau interactif
- Mise à jour automatique de tous les sélecteurs de variables

---

## 🧹 Module 2 — Nettoyage des données

### Détection automatique

L'application détecte toutes les colonnes contenant des valeurs manquantes et affiche :
- Le nombre de valeurs manquantes par colonne
- Le pourcentage de valeurs manquantes
- Un code couleur : 🔴 critique (>30%), 🟡 modéré (>10%), ⚪ faible

### Recommandations automatiques

Selon le type et le taux de valeurs manquantes, l'application recommande automatiquement la meilleure stratégie :

| Situation | Recommandation |
|-----------|---------------|
| NA > 30% | Supprimer la colonne |
| Variable numérique asymétrique | Remplacer par la médiane |
| Variable numérique symétrique | Remplacer par la moyenne |
| Variable qualitative | Remplacer par le mode |

### Méthodes disponibles

- **Suppression** — Supprime les lignes avec NA
- **Médiane** — Pour variables numériques asymétriques
- **Moyenne** — Pour variables numériques symétriques
- **Mode** — Pour variables qualitatives

---

## 📈 Module 3 — Visualisation

L'application détecte automatiquement le type de chaque variable et génère les graphiques appropriés.

### Variable qualitative seule

- **Diagramme en barres** — Effectifs par catégorie avec option de tri
- **Diagramme en secteurs** — Proportions (si nombre de catégories raisonnable)

### Variable quantitative seule

- **Histogramme** — Distribution des valeurs avec largeur de barre ajustable
- **Boxplot** — Résumé statistique (médiane, quartiles, outliers)
- **Courbe de densité** — Distribution lissée

### Deux variables combinées

| X | Y | Graphiques |
|---|---|-----------|
| Quantitative | Quantitative | Nuage de points + droite de régression |
| Quantitative | Qualitative | Violin plot + Boxplot groupé |
| Qualitative | Qualitative | Diagramme en barres groupées |

### Options disponibles

- Choix du thème : Classique, Minimal, Sombre, Ligne bleue
- Nombre maximum de catégories à afficher
- Taille et transparence des points (nuage de points)
- Affichage des comptes sur les barres
- Tri par fréquence

---

## 🔍 Module 4 — Exploration statistique

### Statistiques descriptives

Tableau complet pour toutes les variables numériques :

| Statistique | Description |
|-------------|-------------|
| Minimum | Plus petite valeur observée |
| 1er Quartile | 25% des données en dessous |
| Médiane | Valeur centrale |
| Moyenne | Moyenne arithmétique |
| 3ème Quartile | 75% des données en dessous |
| Maximum | Plus grande valeur observée |

### Matrice de corrélation interactive

- Heatmap interactive avec **Plotly**
- Couleurs : 🔵 Bleu = corrélation positive / 🔴 Rouge = corrélation négative
- Survol pour voir les valeurs exactes
- Interprétation automatique des 5 corrélations les plus fortes

### Régression linéaire

- Sélection de la variable Y (à prédire) et X (explicative)
- Graphique interactif avec droite de régression
- Interprétation automatique en langage naturel :
  - Force de la relation (faible / modérée / forte)
  - Direction (positive / négative)
  - Coefficient R² et son interprétation

---

## 🧪 Module 5 — Tests statistiques

### Tests disponibles

| Test | Utilisation | Variables |
|------|-------------|-----------|
| **Test t** | Comparer deux moyennes | 2 variables numériques |
| **Test du chi²** | Tester l'indépendance | 2 variables qualitatives |
| **ANOVA** | Comparer plusieurs groupes | 1 numérique + 1 qualitative |
| **Test de Wilcoxon** | Comparaison non-paramétrique | 2 variables numériques |

### Interprétation automatique

Chaque test est accompagné d'une explication en langage naturel :
- Ce que le test mesure
- Comment interpréter la p-value
- Conclusion selon le seuil α = 0.05

---

## 🎨 Design

- **Thème** : Purple sophistiqué avec sidebar claire
- **Cartes** : Ombres douces avec effet hover
- **Animations** : Chargement animé (spinner) + fadeIn
- **Responsive** : Adapté à différentes tailles d'écran
- **Code couleur** :
  - 🟣 Violet `#9B59B6` — Éléments principaux
  - 🔵 Bleu `#3498DB` — Graphiques et tableaux
  - 🟢 Vert `#2ECC71` — Succès et validations
  - 🔴 Rouge `#E74C3C` — Alertes et erreurs

---

## 💡 Exemple d'utilisation

1. Lance l'application avec `shiny::runApp("app.R")`
2. Va dans **Importation** → Upload un fichier CSV
3. Va dans **Nettoyage** → Lis les recommandations et applique le nettoyage
4. Va dans **Visualisation** → Sélectionne tes variables et explore les graphiques
5. Va dans **Exploration** → Consulte les statistiques et la matrice de corrélation
6. Va dans **Tests Statistiques** → Choisis un test et interprète les résultats

---

## ⚠️ Limitations

- Supporte uniquement les fichiers **CSV**
- La régression linéaire est limitée à une seule variable explicative
- Le test du chi² nécessite au moins 5 observations par cellule
- Les graphiques en secteurs sont désactivés si trop de catégories

---

## 👤 Auteure

**Eya Bouhmida**
Étudiante en cycle ingénieur — ESSAI, Tunisie

---

## 📄 Licence

MIT License — libre d'utilisation et de modification.
