output "instance_group_manager_self_link" {
  value = google_compute_region_instance_group_manager.mig
}

output "health_check_self_link" {
  value = google_compute_region_health_check.health_check
}