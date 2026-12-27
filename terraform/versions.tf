terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Where the state file is kept. The details are filled in by the pipeline.
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "none" # playground accounts can't register services
}
