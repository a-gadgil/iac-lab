terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

locals {
  nodes = {
    edge-gateway = {
      machine_type = "e2-micro"
      tags         = ["fd-node", "edge-gateway"]
    }
    app-worker = {
      machine_type = "e2-small"
      tags         = ["fd-node", "app-worker"]
    }
    state-store = {
      machine_type = "e2-small"
      tags         = ["fd-node", "state-store"]
    }
  }
}

resource "google_compute_instance" "fleet" {
  for_each     = local.nodes
  name         = "fd-${each.key}-vm"
  machine_type = each.value.machine_type
  zone         = var.zone
  tags         = each.value.tags

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      size  = 15
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
    access_config {} # Ephemeral public IP for SSH & package installs
  }

  scheduling {
    provisioning_model          = "SPOT"
    preemptible                 = true
    automatic_restart           = false
    instance_termination_action = "STOP"
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${trimspace(file(pathexpand(var.ssh_pub_key_path)))}"
  }
}
