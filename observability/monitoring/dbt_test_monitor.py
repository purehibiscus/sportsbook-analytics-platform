from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime

with DAG(
    dag_id="dbt_test_monitor",
    start_date=datetime(2024, 1, 1),
    schedule_interval="0 */6 * * *",
    catchup=False
) as dag:

    run_tests = BashOperator(
        task_id="dbt_tests",
        bash_command="dbt test --target prod"
    )