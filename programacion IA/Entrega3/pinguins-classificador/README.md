# Classificador de pingüins de Palmer

Quatre models (regressió logística, SVM, arbre de decisió i KNN) entrenats sobre el dataset
`penguins` de Seaborn i desplegats amb Flask.

## Ús
```bash
conda env create -f environment.yml
conda activate pinguins
python train_models.py   # entrena i desa models/*.pck
python server.py         # servidor a http://localhost:9696
python client.py         # (en un altre terminal) envia les peticions
```

## Endpoints (POST, JSON)
`/predict_lr`, `/predict_svm`, `/predict_dt`, `/predict_knn`

Exemple de cos:
```json
{"island": "Biscoe", "bill_length_mm": 47.5, "bill_depth_mm": 14.2,
 "flipper_length_mm": 217, "body_mass_g": 5200, "sex": "Female"}
```
