from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime

with DAG(
    dag_id="data_freshness_monitor",
    start_date=datetime(2024, 1, 1),
    schedule_interval="0 * * * *",
    catchup=False
) as dag:

    freshness = BashOperator(
        task_id="dbt_freshness",
        bash_command="dbt source freshness"
    )