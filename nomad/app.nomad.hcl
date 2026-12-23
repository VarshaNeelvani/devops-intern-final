job "devops-intern-final" {
  datacenters = ["devops-dc"]
  type        = "service"

  group "web" {
    count = 1

    network {
      port "http" {
        static = 8080
        to     = 8080
      }
    }

    service {
      name = "devops-intern-final"
      port = "http"

      check {
        name     = "http-health"
        type     = "http"
        path     = "/healthz"
        interval = "10s"
        timeout  = "2s"
      }
    }

    task "nginx" {
      driver = "docker"

      config {
        image = "devops-intern-final:local"
        ports = ["http"]

	network_mode = "metrics_default"
	network_aliases = ["nginx-app"]
      }

      resources {
        cpu    = 200
        memory = 128
      }
    }
  }
}
