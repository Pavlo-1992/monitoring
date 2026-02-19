provider "aws" {
  region = "eu-central-1"    # Replace with your desired region
}

######
# SG #
######
resource "aws_security_group" "monitoring_sg" {
  name = "monitoring-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Grafana
  }

  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp" # Prometheus
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp" # node_exporter
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 9093
    to_port     = 9093
    protocol    = "tcp" # Alertmanager
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#######
# EC2 #
#######
resource "aws_instance" "monitoring" {
  ami           = "ami-01f79b1e4a5c64257" # Ubuntu 24.04 / Replace with the latest AMI ID for your region
  instance_type = "t3.small"
  key_name      = "your-key-pair-name"    # Replace with your actual key pair name
  security_groups = [aws_security_group.monitoring_sg.name]

  user_data = templatefile("user_data_monitoring.sh", {
    docker_compose = file("docker-compose.yml"),
    prometheus_yml = file("prometheus.yml"),
    alertmanager_yml = file("alertmanager.yml"),
    alert_yml = file("alert.yml")
  })

  tags = {
    Name = "monitoring"
  }
}

resource "aws_instance" "apps" {
  count         = 2
  ami           = "ami-01f79b1e4a5c64257" # Ubuntu 24.04 / Replace with the latest AMI ID for your region
  instance_type = "t3.micro"
  key_name      = "your-key-pair-name"    # Replace with your actual key pair name
  security_groups = [aws_security_group.monitoring_sg.name]

  user_data = templatefile("user_data_app.sh", {
    docker_compose = file("docker-compose-app.yml")
  })

  tags = {
    Name = "app-${count.index}"
  }
}
