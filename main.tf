provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

resource "google_compute_instance" "monitoring" {
  name         = "monitoring-server"
  machine_type = "e2-medium"
  zone         = var.zone

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 20
    }
  }

  network_interface {
    network = "default"
    access_config {} # External IP
  }

  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt update -y
    apt install -y docker.io docker-compose
    systemctl enable docker

    cat <<EOT > /home/ubuntu/docker-compose.yml
    version: '3'
    services:
      influxdb:
        image: influxdb:1.8
        ports:
          - "8086:8086"
        environment:
          - INFLUXDB_DB=k6

      grafana:
        image: grafana/grafana:latest
        ports:
          - "3000:3000"
        depends_on:
          - influxdb
    EOT

    cd /home/ubuntu
    docker-compose up -d
  EOF
}

resource "google_compute_firewall" "allow_monitoring" {
  name    = "allow-monitoring"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["3000", "8086"]
  }

  source_ranges = ["0.0.0.0/0"]
}
