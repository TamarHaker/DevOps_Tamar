
provider "google" {
  credentials = file("./service-account-key.json")
  project     = var.project_id
  region      = var.region
}

# Removed the google_compute_network resource
# resource "google_compute_network" "default" {
#   name = "default"
# }

# Define a subnetwork using the existing default network
resource "google_compute_subnetwork" "custom_subnetwork" {
   name          = "${var.name_prefix}-subnetwork"  # Keep as a unique name
  network       = "default"                  # Reference the existing default network
  ip_cidr_range = "10.0.0.0/24"              # Updated to a non-overlapping CIDR range
  region        = var.region
}

resource "google_compute_region_instance_template" "template" {
  name          = "${var.name_prefix}-template"
  machine_type  = "e2-micro"

  disk {
    source_image = "projects/debian-cloud/global/images/family/debian-12"
  }

  network_interface {
    network    = "default"  # Ensure this references the existing default network
    access_config {}
  }

  tags = ["${var.name_prefix}-web-server"]

  metadata_startup_script = file("startup.sh")
}

resource "google_compute_region_instance_group_manager" "mig" {
  name                    = "${var.name_prefix}-mig"
  
  version {
    instance_template = google_compute_region_instance_template.template.self_link
  }
  
  base_instance_name      = "${var.name_prefix}-instance"
  region                  = var.region
  target_size             = 1

  auto_healing_policies {
    health_check      = google_compute_region_health_check.health_check.self_link
    initial_delay_sec = 300
  }

  depends_on = [google_compute_region_instance_template.template, google_compute_region_health_check.health_check]
}

resource "google_compute_region_autoscaler" "autoscaler" {
  name   = "${var.name_prefix}-autoscaler"
  target = google_compute_region_instance_group_manager.mig.self_link

  autoscaling_policy {
    min_replicas = 1
    max_replicas = 3
  }
}

resource "google_compute_region_health_check" "health_check" {
  name                = "${var.name_prefix}-health-check"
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
  name    = "${var.name_prefix}-allow-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["${var.name_prefix}-web-server"]
}

# Firewall rule for health check traffic
resource "google_compute_firewall" "allow_health_check" {
  name    = "${var.name_prefix}-allow-health-check"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]  # Google health check IP ranges
  target_tags   = ["${var.name_prefix}-web-server"]
}