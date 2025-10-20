resource "random_pet" "rg_name" {
  prefix = var.resource_group_name_prefix
}

resource "azurerm_resource_group" "rg" {
  location = var.resource_group_location
  name     = random_pet.rg_name.id
}

resource "random_string" "acr_name" {
  length  = 8
  lower   = true
  numeric = false
  special = false
  upper   = false
}

resource "azurerm_container_registry" "acr" {
  name                = "${random_string.acr_name.result}registry"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false # Diabled for better security, use sp instead

  tags = {
    Environment = "Dev"
  }
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = "${random_string.acr_name.result}aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  dns_prefix          = "infiniaks1"

  default_node_pool {
    name       = "default"
    node_count = 2
    vm_size    = "Standard_DS2_v2"
    zones      = ["1", "2"]
  }

  identity {
    type = "SystemAssigned"
  }

  # Security best practices
  azure_policy_enabled             = true
  oidc_issuer_enabled              = true
  workload_identity_enabled        = true  
  role_based_access_control_enabled = true
  
  network_profile {
    network_plugin    = "azure"  
    load_balancer_sku = "standard"
  }

  # depends_on = [azurerm_role_assignment.enablePulling]
  depends_on = [azurerm_container_registry.acr]

  tags = {
    Environment = "Dev"
  }
}

resource "azurerm_role_assignment" "enablePulling" {
  principal_id                     = azurerm_kubernetes_cluster.aks.identity[0].principal_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true

  depends_on = [
    azurerm_container_registry.acr,
    azurerm_kubernetes_cluster.aks
  ]
}

resource "azurerm_role_assignment" "enablePushing" {
  principal_id                     = azurerm_kubernetes_cluster.aks.identity[0].principal_id
  role_definition_name             = "AcrPush"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true

  depends_on = [
    azurerm_container_registry.acr,
    azurerm_kubernetes_cluster.aks
  ]
}