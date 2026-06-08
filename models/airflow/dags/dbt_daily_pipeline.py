from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime, timedelta

default_args = {
    "owner": "analytics",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="dbt_daily_pipeline",
    default_args=default_args,
    start_date=datetime(2024, 1, 1),
    schedule_interval="0 2 * * *",  # every day 2 AM
    catchup=False,
    tags=["dbt", "production", "daily"]
) as dag:

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command="dbt run --target prod"
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command="dbt test --target prod"
    )

    dbt_docs = BashOperator(
        task_id="dbt_docs_generate",
        bash_command="dbt docs generate"
    )

    dbt_run >> dbt_test >> dbt_docs