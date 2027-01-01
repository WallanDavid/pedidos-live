terraform {
  required_version = ">= 1.9"
  required_providers {
    render = {
      source  = "render-oss/render"
      version = "~> 1.7"
    }
  }
}

# Lê RENDER_API_KEY e RENDER_OWNER_ID do ambiente.
provider "render" {}

resource "render_postgres" "db" {
  name          = "pedidos-db"
  plan          = var.database_plan
  region        = var.region
  version       = "16"
  database_name = "pedidos"
  database_user = "pedidos"
}

resource "render_web_service" "api" {
  name              = "pedidos-api"
  plan              = var.api_plan
  region            = var.region
  health_check_path = "/health"

  runtime_source = {
    docker = {
      repo_url        = var.app_repository
      branch          = var.app_branch
      context         = "."
      dockerfile_path = "./src/Pedidos.Api/Dockerfile"
      auto_deploy     = true
    }
  }

  env_vars = {
    Database__Provider = { value = "Postgres" }
    ConnectionStrings__Pedidos = {
      value = join(";", [
        "Host=${render_postgres.db.id}",
        "Database=pedidos",
        "Username=pedidos",
        "Password=${render_postgres.db.connection_info.password}",
      ])
    }
  }
}

resource "render_static_site" "web" {
  name           = "pedidos-web"
  repo_url       = var.app_repository
  branch         = var.app_branch
  root_directory = "frontend"
  build_command  = "npm ci && npm run build"
  publish_path   = "dist"
  auto_deploy    = true

  # Mesmo papel do nginx.conf: /api vai para a API e o resto cai no index.html.
  routes = [
    { type = "rewrite", source = "/api/*", destination = "${render_web_service.api.url}/*" },
    { type = "rewrite", source = "/*", destination = "/index.html" },
  ]
}
