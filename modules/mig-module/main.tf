# Instance Template
resource "google_compute_region_instance_template" "template" {
  name          = "${var.environment}-${var.name_prefix}-template"
  machine_type  = var.machine_type

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
  }

  network_interface {
    network    = "default"
    access_config {}
  }

  tags = ["${var.environment}-${var.name_prefix}-web-server"]

  metadata_startup_script = file("${path.root}/../startup.sh")

  # Set preemptible for testing environment
  scheduling {
    preemptible = var.preemptible
  }
}

# Managed Instance Group
resource "google_compute_region_instance_group_manager" "mig" {
  name                    = "${var.environment}-${var.name_prefix}-mig"
  
  version {
    instance_template = google_compute_region_instance_template.template.self_link
  }
  
  base_instance_name      = "${var.environment}-${var.name_prefix}-instance"
  region                  = var.region
  target_size             = var.min_replicas

  auto_healing_policies {
    health_check      = google_compute_region_health_check.health_check.self_link
    initial_delay_sec = 300
  }

  depends_on = [google_compute_region_instance_template.template, google_compute_region_health_check.health_check]
}

# Autoscaler
resource "google_compute_region_autoscaler" "autoscaler" {
  name   = "${var.environment}-${var.name_prefix}-autoscaler"
  target = google_compute_region_instance_group_manager.mig.self_link

  autoscaling_policy {
    min_replicas = var.min_replicas
    max_replicas = var.max_replicas
  }
}

# Health Check
resource "google_compute_region_health_check" "health_check" {
  name                = "${var.environment}-${var.name_prefix}-health-check"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2

  http_health_check {
    port = 80
    request_path = "/"
  }
}

# Firewall rule for HTTP traffic
resource "google_compute_firewall" "allow_http" {
  name    = "${var.environment}-${var.name_prefix}-allow-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.environment}-${var.name_prefix}-web-server"]
}

# Firewall rule for health check traffic (least privilege)
resource "google_compute_firewall" "allow_health_check" {
  name    = "${var.environment}-${var.name_prefix}-allow-health-check"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]  # Google health check IP ranges only
  target_tags   = ["${var.environment}-${var.name_prefix}-web-server"]
}
