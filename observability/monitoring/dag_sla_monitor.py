from airflow import DAG
from airflow.operators.python import PythonOperator
from datetime import datetime

def check_sla():
    print("Checking DAG SLA violations...")

with DAG(
    dag_id="dag_sla_monitor",
    start_date=datetime(2024, 1, 1),
    schedule_interval="@hourly",
    catchup=False
) as dag:

    sla_check = PythonOperator(
        task_id="sla_check",
        python_callable=check_sla
    )