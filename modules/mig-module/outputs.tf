output "instance_group_manager_self_link" {
  description = "Self link of the managed instance group"
  value       = google_compute_region_instance_group_manager.mig.self_link
}

output "health_check_self_link" {
  description = "Self link of the health check"
  value       = google_compute_region_health_check.health_check.self_link
}

output "instance_template_self_link" {
  description = "Self link of the instance template"
  value       = google_compute_region_instance_template.template.self_link
}

output "autoscaler_self_link" {
  description = "Self link of the autoscaler"
  value       = google_compute_region_autoscaler.autoscaler.self_link
}

output "firewall_rules" {
  description = "Names of created firewall rules"
  value = [
    google_compute_firewall.allow_http.name,
    google_compute_firewall.allow_health_check.name
  ]
}
