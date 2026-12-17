"""Entrena 4 classificadors sobre el dataset de pingüins de Palmer i els serialitza."""
import pickle

import pandas as pd
import seaborn as sns
from sklearn.feature_extraction import DictVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC
from sklearn.tree import DecisionTreeClassifier

# 1. Càrrega i neteja ---------------------------------------------------------
df = sns.load_dataset("penguins")
df = df.dropna()                      # esborram les files amb algun NA
print("Files després d'esborrar NA:", len(df))

# 2. Variable objectiu en format numèric -------------------------------------
species_map = {"Adelie": 0, "Chinstrap": 1, "Gentoo": 2}
df["species"] = df["species"].map(species_map)

categorical = ["island", "sex"]
numerical = ["bill_length_mm", "bill_depth_mm", "flipper_length_mm", "body_mass_g"]

# 3. Divisió 80% entrenament / 20% prova --------------------------------------
df_train, df_test = train_test_split(df, test_size=0.2, random_state=1,
                                     stratify=df["species"])
y_train = df_train["species"].values
y_test = df_test["species"].values

# 4. Escalat estàndard de les numèriques (ajustat NOMÉS amb train) ------------
sc = StandardScaler()
sc.fit(df_train[numerical])


def prepare(df_part, dv=None):
    """Escala les numèriques i fa one-hot de les categòriques amb DictVectorizer."""
    df_part = df_part[categorical + numerical].copy()
    df_part[numerical] = sc.transform(df_part[numerical])
    dicts = df_part.to_dict(orient="records")
    if dv is None:                      # només amb el conjunt d'entrenament
        dv = DictVectorizer(sparse=False)
        X = dv.fit_transform(dicts)
    else:
        X = dv.transform(dicts)
    return X, dv


X_train, dv = prepare(df_train)
X_test, _ = prepare(df_test, dv)
print("Característiques:", dv.get_feature_names_out().tolist())

# 5. Models -------------------------------------------------------------------
models = {
    "lr": LogisticRegression(C=1.0, max_iter=1000, random_state=1),
    "svm": SVC(kernel="rbf", C=1.0, gamma="scale", random_state=1),
    "dt": DecisionTreeClassifier(criterion="gini", max_depth=4, random_state=1),
    "knn": KNeighborsClassifier(n_neighbors=5, p=2, metric="minkowski"),
}

# 6. Entrenament, avaluació i serialització ----------------------------------
for name, model in models.items():
    model.fit(X_train, y_train)
    acc = accuracy_score(y_test, model.predict(X_test))
    print(f"{name:>4}: accuracy test = {acc:.3f}")
    with open(f"models/{name}.pck", "wb") as f:
        pickle.dump((dv, sc, model), f)

print("Models desats a la carpeta models/")
