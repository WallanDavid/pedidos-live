variable "app_repository" {
  description = "Repositório da aplicação."
  type        = string
  default     = "https://github.com/WallanDavid/teste-dev-junior"
}

variable "app_branch" {
  description = "Branch publicada."
  type        = string
  default     = "main"
}

variable "region" {
  description = "Região do Render."
  type        = string
  default     = "virginia"
}

variable "api_plan" {
  description = "Plano da API no Render."
  type        = string
  default     = "starter"
}

variable "database_plan" {
  description = "Plano do banco no Render."
  type        = string
  default     = "basic_256mb"
}
