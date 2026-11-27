terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "prefixo" {
  description = "Prefixo dos recursos"
  default     = "unyleya-janaine"
}

variable "imagem" {
  description = "Imagem de container publicada no Docker Hub"
  default     = "janameira/mobead:latest"
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.prefixo}"
  location = "Chile Central"
}

resource "azurerm_service_plan" "plan" {
  name                = "asp-${var.prefixo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux"
  sku_name            = "B1"
}

resource "azurerm_linux_web_app" "app" {
  name                = "app-${var.prefixo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_service_plan.plan.location
  service_plan_id     = azurerm_service_plan.plan.id
  https_only          = true

  site_config {
    always_on = true

    application_stack {
      docker_image_name   = var.imagem
      docker_registry_url = "https://index.docker.io"
    }
  }

  app_settings = {
    WEBSITES_PORT = "80"
  }
}

output "url_da_aplicacao" {
  value = "https://${azurerm_linux_web_app.app.default_hostname}"
}

output "nome_do_web_app" {
  value = azurerm_linux_web_app.app.name
}