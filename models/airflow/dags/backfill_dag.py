from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime

with DAG(
    dag_id="dbt_backfill_pipeline",
    start_date=datetime(2024, 1, 1),
    schedule_interval=None,  # manual trigger only
    catchup=False,
    tags=["dbt", "backfill"]
) as dag:

    backfill_run = BashOperator(
        task_id="dbt_backfill",
        bash_command="""
        dbt run --target prod --vars '{"start_date": "{{ dag_run.conf.get('start_date') }}", "end_date": "{{ dag_run.conf.get('end_date') }}"}'
        """
    )

    backfill_test = BashOperator(
        task_id="dbt_test_backfill",
        bash_command="dbt test --target prod"
    )

    backfill_run >> backfill_test