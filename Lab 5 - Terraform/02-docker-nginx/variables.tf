variable "external_port" {
  description = "Port local exposé pour Nginx."
  type        = number
  default     = 8080

  validation {
    condition     = var.external_port >= 1 && var.external_port <= 65535
    error_message = "external_port doit être compris entre 1 et 65535."
  }
}
