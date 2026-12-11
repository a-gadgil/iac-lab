variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "asia-south1-a"
}

variable "admin_cidr" {
  description = "Your local public IP in CIDR notation (e.g., 203.0.113.10/32) for SSH ingress"
  type        = string
}

variable "ssh_user" {
  description = "OS login username for SSH key injection"
  type        = string
  default     = "aditya"
}

variable "ssh_pub_key_path" {
  description = "Path to local SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}
