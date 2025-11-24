
# Stg Account with Static Website Hosting
# This Terraform script creates an Azure Resource Group and a Storage Account with Static Website Hosting enabled.  
# Resource Group
resource "azurerm_resource_group" "static_site" {
  name     = "rg-static-site-1"
  location = "East US"
}

# Storage Account with Static Website Enabled
resource "azurerm_storage_account" "static_site" {
  name                     = "ahicontainersamples02221"  # must be globally unique
  resource_group_name      = azurerm_resource_group.static_site.name
  location                 = azurerm_resource_group.static_site.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  static_website {
    index_document     = "index.html"
    error_404_document = "404.html"
  }
}

resource "azurerm_storage_container" "static_web" {
  name                  = "$web"
  storage_account_name  = azurerm_storage_account.static_site.name
  container_access_type = "blob"
}

# Upload All Files in sampleproject/ into $web Container
# This will upload all files in the sampleproject directory to the $web container in the storage account
resource "azurerm_storage_blob" "website_files" {
  for_each = fileset("${path.module}/sampleproject", "**/*.*")

  name                   = each.key
  storage_account_name   = azurerm_storage_account.static_site.name
  storage_container_name = azurerm_storage_container.static_web.name
  type                   = "Block"
  source                 = "${path.module}/sampleproject/${each.key}"
  content_type           = lookup(var.mime_types, lower(split(".", each.key)[length(split(".", each.key)) - 1]), "application/octet-stream")

  depends_on = [
    azurerm_storage_account.static_site
  ]
}

# MIME Types Map
variable "mime_types" {
  type = map(string)
  default = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    png  = "image/png"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    svg  = "image/svg+xml"
    json = "application/json"
    eot  = "application/vnd.ms-fontobject"
    ttf  = "font/ttf"
    woff = "font/woff"
    woff2 = "font/woff2"
    ico  = "image/x-icon"
  }
}
