# Models (stage 4)

<!--
Built by hand, no AutoML.
- xg/: shot-level expected goals model trained on gold.fct_shot features
  (distance, angle, body part, situation). Compare against the vendor's xG.
- outcome/: pre-match outcome model (home/draw/away probabilities) for evaluating
  form and strength signals. Reported as a forecasting metric only; no betting use.
- Training and inference on serverless; tracked in MLflow, models in Unity Catalog.
-->
