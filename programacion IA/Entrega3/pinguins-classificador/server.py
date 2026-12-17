"""Servei web Flask que exposa els 4 models: /predict_lr, /predict_svm, /predict_dt, /predict_knn"""
import pickle

import pandas as pd
from flask import Flask, jsonify, request

NUMERICAL = ["bill_length_mm", "bill_depth_mm", "flipper_length_mm", "body_mass_g"]
CATEGORICAL = ["island", "sex"]
SPECIES = {0: "Adelie", 1: "Chinstrap", 2: "Gentoo"}


def load(name):
    with open(f"models/{name}.pck", "rb") as f:
        return pickle.load(f)          # (dv, sc, model)


MODELS = {name: load(name) for name in ["lr", "svm", "dt", "knn"]}
app = Flask("penguins")


def predict_single(penguin, dv, sc, model):
    df = pd.DataFrame([penguin])[CATEGORICAL + NUMERICAL]
    df[NUMERICAL] = sc.transform(df[NUMERICAL])
    X = dv.transform(df.to_dict(orient="records"))
    y_pred = int(model.predict(X)[0])
    # SVC no té predict_proba per defecte: en aquest cas no retornam probabilitat
    if hasattr(model, "predict_proba"):
        return y_pred, round(float(model.predict_proba(X)[0][y_pred]), 3)
    return y_pred, None


def make_endpoint(name):
    def endpoint():
        penguin = request.get_json()
        dv, sc, model = MODELS[name]
        y_pred, prob = predict_single(penguin, dv, sc, model)
        return jsonify({
            "model": name,
            "species_id": y_pred,
            "species": SPECIES[y_pred],
            "probability": prob,
        })
    endpoint.__name__ = f"predict_{name}"
    return endpoint


for name in MODELS:
    app.route(f"/predict_{name}", methods=["POST"])(make_endpoint(name))

if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=9696)
