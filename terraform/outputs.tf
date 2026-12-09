output "app_url" {
  description = "Јавен URL на апликацијата"
  value       = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}

output "key_vault_name" {
  value = azurerm_key_vault.main.name
}
