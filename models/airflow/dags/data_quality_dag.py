from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime, timedelta

default_args = {
    "owner": "analytics",
    "retries": 1,
    "retry_delay": timedelta(minutes=10),
}

with DAG(
    dag_id="data_quality_pipeline",
    default_args=default_args,
    start_date=datetime(2024, 1, 1),
    schedule_interval="0 */6 * * *",  # every 6 hours
    catchup=False,
    tags=["data_quality", "monitoring"]
) as dag:

    freshness_check = BashOperator(
        task_id="dbt_source_freshness",
        bash_command="dbt source freshness"
    )

    schema_test = BashOperator(
        task_id="dbt_tests",
        bash_command="dbt test --target prod"
    )

    anomaly_check = BashOperator(
        task_id="custom_fraud_check",
        bash_command="python scripts/run_fraud_checks.py"
    )

    freshness_check >> schema_test >> anomaly_check