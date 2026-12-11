resource "google_compute_network" "vpc" {
  name                    = "fooddelivery-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = "fooddelivery-subnet"
  ip_cidr_range = "10.10.0.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}

# 1. SSH access strictly from your local IP across all 3 nodes for Ansible orchestration
resource "google_compute_firewall" "allow_ssh" {
  name    = "fd-allow-ssh-admin"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [var.admin_cidr]
  target_tags   = ["fd-node"]
}

# 2. Public HTTP ingress (:8080) strictly to edge-gateway-vm
resource "google_compute_firewall" "allow_public_gateway" {
  name    = "fd-allow-public-gateway"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["edge-gateway"]
}

# 3. East-West: edge-gateway -> app-worker (:8081)
resource "google_compute_firewall" "allow_gateway_to_app" {
  name    = "fd-allow-gateway-to-app"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["8081"]
  }

  source_tags = ["edge-gateway"]
  target_tags = ["app-worker"]
}

# 4. East-West: app-worker -> state-store (:5432 PostgreSQL, :6379 Redis)
resource "google_compute_firewall" "allow_app_to_state" {
  name    = "fd-allow-app-to-state"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["5432", "6379"]
  }

  source_tags = ["app-worker"]
  target_tags = ["state-store"]
}
