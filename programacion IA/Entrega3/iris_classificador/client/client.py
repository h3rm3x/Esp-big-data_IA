"""Client que envia 2 peticions a cada un dels 4 models i mostra les respostes."""
import requests

URL = "http://localhost:8000/predict/{}"

penguins = [
    {   # Exemplar típic d'Adèlia (bec curt i profund)
        "island": "Torgersen", "sex": "Male",
        "bill_length_mm": 39.1, "bill_depth_mm": 18.7,
        "flipper_length_mm": 181.0, "body_mass_g": 3750.0,
    },
    {   # Exemplar típic de Gentoo (aleta llarga i molt de pes)
        "island": "Biscoe", "sex": "Female",
        "bill_length_mm": 46.5, "bill_depth_mm": 14.5,
        "flipper_length_mm": 213.0, "body_mass_g": 4400.0,
    },
    {   # Exemplar típic de Chinstrap (bec llarg i profund)
        "island": "Dream", "sex": "Male",
        "bill_length_mm": 50.9, "bill_depth_mm": 19.1,
        "flipper_length_mm": 196.0, "body_mass_g": 3550.0,
    },
]

# Assignam 2 pingüins diferents a cada model
requests_plan = {
    "lr":  [penguins[0], penguins[2]],
    "svm": [penguins[1], penguins[2]],
    "dt":  [penguins[0], penguins[1]],
    "knn": [penguins[2], penguins[0]],
}

for model_name, plan in requests_plan.items():
    print(f"\n===== Model: {model_name.upper()} =====")
    for penguin in plan:
        response = requests.post(URL.format(model_name), json=penguin).json()
        print("Dades enviades:", penguin)
        print("Resposta:      ", response)
