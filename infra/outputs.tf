output "url" {
  description = "Endereço da demo."
  value       = render_static_site.web.url
}

output "database_url" {
  description = "Conexão externa, usada pelo reset noturno."
  value       = render_postgres.db.connection_info.external_connection_string
  sensitive   = true
}
