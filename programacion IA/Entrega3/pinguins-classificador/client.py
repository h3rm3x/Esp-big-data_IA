"""Client que envia 2 peticions a cada un dels 4 models i mostra les respostes."""
import requests

URL = "http://localhost:9696"

penguins = [
    # Exemplar típic d'Adelie (bec curt i profund, illa Torgersen)
    {"island": "Torgersen", "bill_length_mm": 39.1, "bill_depth_mm": 18.7,
     "flipper_length_mm": 181, "body_mass_g": 3750, "sex": "Male"},
    # Exemplar típic de Gentoo (aleta llarga, molt pesant, illa Biscoe)
    {"island": "Biscoe", "bill_length_mm": 47.5, "bill_depth_mm": 14.2,
     "flipper_length_mm": 217, "body_mass_g": 5200, "sex": "Female"},
    # Exemplar típic de Chinstrap (bec llarg però profund, illa Dream)
    {"island": "Dream", "bill_length_mm": 50.0, "bill_depth_mm": 19.5,
     "flipper_length_mm": 196, "body_mass_g": 3900, "sex": "Male"},
]

for model in ["lr", "svm", "dt", "knn"]:
    print(f"===== Model: {model} =====")
    for p in penguins:
        r = requests.post(f"{URL}/predict_{model}", json=p).json()
        print(f"Entrada: {p}")
        print(f"Resposta: {r}\n")
