variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "project" {
  description = "Кратко име на проектот (се користи во имињата на ресурсите)"
  type        = string
  default     = "securecicd"
}

variable "environment" {
  description = "Околина (dev, test, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure регион"
  type        = string
  default     = "westeurope"
}

variable "container_image" {
  description = "Docker слика што се деплојира"
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "app_version" {
  description = "Верзија што апликацијата ја враќа на /"
  type        = string
  default     = "0.1.0"
}

variable "tags" {
  description = "Tags за сите ресурси"
  type        = map(string)
  default = {
    project = "secure-cicd-demo"
    managed = "terraform"
  }
}
