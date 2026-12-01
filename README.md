# Détection de fraude sur paiements mobiles simulés

Projet de détection de transactions frauduleuses avec PySpark, Databricks, Spark MLlib, Delta Lake, SQL et MLflow.

> **Périmètre.** PaySim est un jeu de données synthétique de paiements mobiles. Ce projet n'utilise pas de transactions bancaires françaises réelles et ne constitue pas un système de détection en production.

## Objectif

Construire un pipeline reproductible qui prépare les données, entraîne un modèle de classification sur des transactions simulées, mesure les alertes et expose les résultats dans des tables Delta et des vues SQL.

## Architecture

1. **Bronze** : ingestion du CSV PaySim dans `workspace.default.transactions_bronze`.
2. **Silver** : sélection et typage des champs utiles dans `workspace.default.transactions_silver`.
3. **Features** : variables disponibles avant la transaction (`step`, `type`, `amount`, `oldbalanceOrg`, `oldbalanceDest`). La cible est `isFraud`, renommée `label`. `isFlaggedFraud` est exclue.
4. **Modèle** : régression logistique Spark MLlib avec pondération des classes et encodage de `type`.
5. **Évaluation** : validation chronologique pour le seuil, puis évaluation sur les steps 595-743.
6. **Restitution** : prédictions Delta, vues SQL, visualisations Databricks et suivi du modèle dans MLflow.

Voir [l'architecture détaillée](docs/architecture.md), les [requêtes SQL](sql/analysis.sql) et le [notebook Databricks](notebooks/paysim_fraud_detection.ipynb).

## Résultats observés

Sur la période de test (steps 595-743), au seuil 0,50 :

| Indicateur | Résultat |
|---|---:|
| Transactions évaluées | 123 580 |
| Fraudes réelles | 1 654 |
| Fraudes détectées | 1 634 |
| Fausses alertes | 47 800 |
| Fraudes manquées | 20 |
| Précision | 3,31 % |
| Rappel | 98,79 % |
| Aire sous la courbe précision-rappel | 0,271 |

Le modèle détecte presque toutes les fraudes, mais génère beaucoup de fausses alertes. Dans le test, une règle signalant tous les `CASH_OUT` et `TRANSFER` aurait détecté les 1 654 fraudes, avec 49 632 fausses alertes. Le modèle émet 1 852 alertes de moins, au prix de 20 fraudes manquées.

Les fraudes sont aussi réparties différemment dans le temps : environ 0,11 % des transactions d'entraînement sont frauduleuses, contre 1,34 % dans le test. Cette variation est un constat du jeu PaySim et doit être considérée lors de l'interprétation.

## Données

Télécharger le CSV depuis [PaySim sur Kaggle](https://www.kaggle.com/datasets/ealaxi/paysim1). Le fichier brut n'est pas inclus dans ce dépôt. Consulter la page de la source pour les conditions de réutilisation et citer les auteurs du jeu de données.

Dans Databricks, importer le CSV dans un volume Unity Catalog puis remplacer le chemin `VOLUME_PATH` dans le notebook par `/Volumes/<catalogue>/<schéma>/<volume>`. Le CSV complet est volumineux ; il ne doit pas être ajouté à Git.

## Reproduction dans Databricks

1. Ouvrir un notebook Python sur Databricks avec Spark MLlib et MLflow.
2. Importer `notebooks/paysim_fraud_detection.ipynb` dans l'espace de travail Databricks.
3. Adapter la variable `chemin` au CSV dans le volume Unity Catalog et remplacer `workspace.default` dans les noms de tables si nécessaire.
4. Exécuter les cellules dans l'ordre. Le notebook crée les tables Bronze/Silver, entraîne et évalue le modèle, enregistre les prédictions et journalise le modèle dans MLflow.
5. Exécuter `sql/analysis.sql` pour créer et consulter les vues de synthèse.

Le dossier temporaire MLflow doit être situé dans le volume Unity Catalog indiqué par `VOLUME_PATH`, car le calcul Serverless l'exige pour les modèles Spark.

## Structure

```text
.
|-- README.md
|-- data/README.md
|-- docs/architecture.md
|-- notebooks/paysim_fraud_detection.ipynb
|-- sql/analysis.sql
`-- .gitignore
```

## Limites

- PaySim simule des paiements mobiles et ne représente pas directement les virements instantanés SEPA.
- Le jeu est synthétique ; ses motifs de fraude ne doivent pas être généralisés au monde bancaire réel.
- Le fort changement du taux de fraude entre entraînement et test affecte les résultats.
- La précision faible implique une charge importante de revue humaine.
- Le modèle est un prototype batch et non une solution temps réel ou une décision automatique de blocage.

## Pistes d'amélioration

- Comparer les seuils sur une période de validation et expliciter le coût des faux positifs et des fraudes manquées.
- Étudier la dérive temporelle et tester plusieurs fenêtres chronologiques.
- Ajouter une analyse de calibration et une explication des variables.
- Comparer avec un modèle d'arbres et documenter le gain mesuré sur la même validation.
- Construire un tableau de bord avec les indicateurs globaux et la performance par type.
