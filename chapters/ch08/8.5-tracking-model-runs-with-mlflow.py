# Databricks AI/BI and Advanced Analytics (January 2027 edition)
# Listing from section 8.5: Tracking model runs with MLflow

import mlflow
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.metrics import average_precision_score

mlflow.set_registry_uri("databricks-uc")
mlflow.set_experiment("/Shared/retail/stockout_risk")

with mlflow.start_run(run_name="gbm_trailing_features"):
    params = {"max_depth": 6, "learning_rate": 0.05, "max_iter": 300}
    mlflow.log_params(params)
    mlflow.log_param("train_end_date", "2026-08-23")

    model = HistGradientBoostingClassifier(**params)
    model.fit(X_train, y_train)

    scores = model.predict_proba(X_test)[:, 1]
    mlflow.log_metric("pr_auc", average_precision_score(y_test, scores))

    mlflow.sklearn.log_model(
        model,
        name="model",              # MLflow 3; use artifact_path= on MLflow 2
        input_example=X_train.head(5),
        registered_model_name="retail.analytics.stockout_risk",
    )
