variable "prefix" {
  type        = string
  default     = "azdevops"
}

variable "resource_group_name" {
  type        = string
  default     = "rg-azure-devops-platform"
}

variable "location" {
  type        = string
  default     = "westeurope"
}

variable "tags" {
  type = map(string)
  default = {
    Project     = "azure-devops-platform"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

variable "vnet_address_space" {
  type    = list(string)
  default = ["10.10.0.0/16"]
}

variable "container_apps_subnet_prefix" {
  type    = string
  default = "10.10.1.0/23"
}

variable "private_subnet_prefix" {
  type    = string
  default = "10.10.3.0/24"
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "environment" {
  type    = string
  default = "production"
}

variable "container_image" {
  type        = string
  default     = ""
  description = "Full image path in ACR, e.g. myacr.azurecr.io/api:latest"
}

variable "container_cpu" {
  type    = number
  default = 0.5
}

variable "container_memory" {
  type    = string
  default = "1Gi"
}

variable "min_replicas" {
  type    = number
  default = 1
}

variable "max_replicas" {
  type    = number
  default = 3
}

variable "alert_email" {
  type    = string
  default = "admin@example.com"
}
