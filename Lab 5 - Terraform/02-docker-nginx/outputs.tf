output "nginx_url" {
  description = "URL locale du conteneur Nginx."
  value       = "http://localhost:${var.external_port}"
}
