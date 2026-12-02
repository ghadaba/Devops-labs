terraform {
  required_version = ">= 1.5"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

module "home" {
  source   = "./modules/static-web"
  filename = "index"
  title    = "Bienvenue dans le module"
}

output "generated_file" {
  description = "Chemin de la page HTML générée."
  value       = module.home.filepath
}
