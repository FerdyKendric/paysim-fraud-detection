# Donnees PaySim

Le CSV n'est pas stocke dans Git : il pese plusieurs centaines de Mo et doit etre telecharge depuis la source.

1. Telecharger l'archive depuis [PaySim sur Kaggle](https://www.kaggle.com/datasets/ealaxi/paysim1).
2. Extraire le fichier `PS_20174392719_1491204439457_log.csv` (le nom peut varier legerement selon l'archive).
3. Importer le CSV dans un volume Unity Catalog Databricks.
4. Renseigner le chemin du volume dans `VOLUME_PATH` dans le notebook.

Le jeu PaySim est synthetique et simule des transactions de mobile money. Ne pas le decrire comme des donnees bancaires francaises ou comme un flux SEPA reel. Consulter la page Kaggle pour la licence et citer les auteurs lors de la reutilisation.
