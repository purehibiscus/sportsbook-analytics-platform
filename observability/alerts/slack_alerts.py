import requests

SLACK_WEBHOOK = "https://hooks.slack.com/services/XXX/YYY/ZZZ"

def send_slack_alert(context):
    dag = context.get("dag_run").dag_id
    task = context.get("task_instance").task_id
    log_url = context.get("task_instance").log_url

    message = {
        "text": f"""
🚨 AIRFLOW FAILURE 🚨
DAG: {dag}
Task: {task}
Logs: {log_url}
"""
    }

    requests.post(SLACK_WEBHOOK, json=message)