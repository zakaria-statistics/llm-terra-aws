variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "allowed_cidr" {
  description = "Addresses allowed to reach SSH and the web interface, for example 203.0.113.10/32"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "admin_email" {
  description = "Email of the first Open WebUI administrator"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.xlarge"
}
