# Architecture du pipeline

```mermaid
flowchart LR
    A[CSV PaySim synthetique] --> B[Volume Unity Catalog]
    B --> C[PySpark - Bronze Delta]
    C --> D[PySpark nettoyage et typage]
    D --> E[Silver Delta]
    E --> F[Features transactionnelles]
    F --> G[Split chronologique]
    G --> H[Modele Spark MLlib pondere]
    H --> I[Evaluation et seuil]
    I --> J[Predictions Delta]
    J --> K[Vues SQL]
    K --> L[Visualisations Databricks]
    H --> M[Run MLflow: parametres, metriques, modele]
```

## Choix de conception

- **Bronze et Silver** separent l'ingestion de la preparation.
- **Split temporel** : entrainement final sur les steps 1-594 ; evaluation sur 595-743. Un modele de validation utilise les steps 1-499 et valide le seuil sur 500-594.
- **Variables** : `step`, `type`, `amount`, `oldbalanceOrg`, `oldbalanceDest`. `isFraud` est la cible ; `isFlaggedFraud` n'est pas une entree du modele.
- **Classes desequilibrees** : ponderation des classes pendant l'entrainement.
- **Seuil** : 0,50, retenu parmi les seuils testes sur validation pour un rappel superieur ou egal a 95 %.
- **Restitution** : les predictions sont conservees dans une table Delta et agregees par SQL pour le tableau de bord.
