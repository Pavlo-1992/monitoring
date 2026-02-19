AWS Monitoring Stack (Prometheus + Grafana + Alertmanager)
==========================================================

This repository contains an example of a fully automated **monitoring stack** for AWS EC2,
built using **Terraform** та **Docker Compose**.

The project demonstrates core DevOps practices:

• Infrastructure as Code

• Automated EC2 bootstrap

• Host monitoring

• Alerting with Telegram notifications

How It Works
------------- 

Terraform
---------
• Provisions EC2 instances

• Configures Security Groups

• Passes `user_data` for initial instance configuration

user_data (cloud-init)
---------------------
• Installs Docker

• Runs Docker Compose

• Automatically starts all required services

Prometheus
----------
• Collects metrics from application instances via `node_exporter`

• Periodically evaluates alert rules using PromQL

Alertmanager
------------
• Receives alerts from Prometheus

• Routes and sends notifications to Telegram

Implemented Alert
-----------------

InstanceDown

• Triggers if `node_exporter` is unavailable for more than 1 minute

• аAlert state changes to `FIRING`

• Sends a notification to Telegram

(CPU / RAM / Disk alerts can be easily added.)

Deployment
------

1. Clone the repository
```
git clone <your_repo_url>
```

2. From the root directory, run Terraform.
   
During provisioning:

• EC2 instances are created

• `user_data` scripts are automatically executed

• All required packages and dependencies are installed

3. Configure Prometheus.
   
SSH into the monitoring instance and add the <public_ip> of the <app> group instances to prometheus.yml::
```
vi /opt/monitoring/prometheus.yml
```

4. Configure Alertmanager
   
In alertmanager.yml, specify your `BOT_TOKEN` and `CHAT_ID` created via the Telegram Bot API:
```
vi /opt/monitoring/alertmanager.yml
```

5. Start the Monitoring Stack
```
docker-compose  -f /opt/monitoring/docker-compose.yml up -d
```

Open in your browser and use default credentials login - admin and password - admin
```
http://MONITORING_PUBLIC_IP:3000
```
![GRAFANA](screen/grafana.jpg)

Add Prometheus as a Data Source
Go to: Connections → Data sources → Add data source → Prometheus
In the Connection URL field, enter:
```
http://prometheus:9090
```
Save the configuration.

![GRAFANA](screen/grafana_add.jpg)

Import Dashboard
Go to: Dashboards → Create Dashboard → Import and nsert ID: 1860 → Click Load → Click Import

![GRAFANA](screen/grafana_dashboards.jpg)

Alert Testing
-------------

To test:
1. SSH into one of the app instances
2. Stop the `node_exporter` container
   
![alert](screen/alert.jpg)

After a short time, you will receive a Telegram alert notification.

![alert](screen/alert_tg.jpg)

Service Recovery
----------------
After restarting the container Prometheus detects service recovery and Alertmanager sends a recovery notification

![alert](screen/alert_start.jpg)


Conclusion
----------

Within this project, the following was accomplished:

Implemented Infrastructure as Code using Terraform

Automated EC2 instance bootstrap

Deployed a full monitoring stack (Prometheus + Grafana + Alertmanager)

Configured alerting with Telegram delivery

Completed the full monitoring lifecycle: metric → alert → notification


