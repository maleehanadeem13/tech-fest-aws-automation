variable "region" {
  type    = string
  default = "us-east-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "Use a free-tier size: t2.micro or t3.micro."
  }
}

variable "server_count" {
  type    = number
  default = 2
  validation {
    condition     = var.server_count >= 2 && var.server_count <= 4
    error_message = "server_count must be between 2 and 4."
  }
}

variable "my_ip" {
  type        = string
  description = "Your public IP with /32"
  validation {
    condition     = can(cidrhost(var.my_ip, 0)) && endswith(var.my_ip, "/32")
    error_message = "my_ip must look like 1.2.3.4/32."
  }
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/techfest-key.pub"
}
