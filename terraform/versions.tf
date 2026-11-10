terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.105"
    }
    dynatrace = {
      source  = "dynatrace-oss/dynatrace"
      version = "~> 1.62"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Reads DYNATRACE_ENV_URL and DYNATRACE_API_TOKEN from environment variables
provider "dynatrace" {}
