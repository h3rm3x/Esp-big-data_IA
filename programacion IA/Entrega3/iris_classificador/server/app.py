"""Servei web Flask que exposa els 4 models de classificació de pingüins."""
import pickle
from pathlib import Path

import pandas as pd
from flask import Flask, jsonify, request

MODELS_DIR = Path(__file__).resolve().parent.parent / "models"
NUMERICAL = ["bill_length_mm", "bill_depth_mm", "flipper_length_mm", "body_mass_g"]
SPECIES = {0: "Adelie", 1: "Chinstrap", 2: "Gentoo"}

# Deserialitzam cada model una sola vegada, en arrencar el servidor
models = {}
for name in ["lr", "svm", "dt", "knn"]:
    with open(MODELS_DIR / f"{name}.pck", "rb") as f:
        models[name] = pickle.load(f)          # (dv, scaler, model)

app = Flask("pinguins")


def predict_single(penguin, dv, scaler, model):
    df = pd.DataFrame([penguin])
    df[NUMERICAL] = scaler.transform(df[NUMERICAL])
    X = dv.transform(df.to_dict(orient="records"))
    pred = int(model.predict(X)[0])
    # SVC sense probability=True no té predict_proba
    proba = model.predict_proba(X)[0] if hasattr(model, "predict_proba") else None
    return pred, proba


@app.route("/predict/<model_name>", methods=["POST"])
def predict(model_name):
    if model_name not in models:
        return jsonify({"error": f"Model '{model_name}' desconegut"}), 404
    penguin = request.get_json()
    dv, scaler, model = models[model_name]
    pred, proba = predict_single(penguin, dv, scaler, model)
    result = {"model": model_name, "species_code": pred, "species": SPECIES[pred]}
    if proba is not None:
        result["probabilities"] = {SPECIES[i]: round(float(p), 3) for i, p in enumerate(proba)}
    return jsonify(result)


if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=8000)
