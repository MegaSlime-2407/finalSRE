resource "kubernetes_namespace" "shop" {
  metadata {
    name = var.namespace
    labels = {
      "app.kubernetes.io/part-of" = "shop-platform"
    }
  }
}

resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = var.monitoring_namespace
    labels = {
      "app.kubernetes.io/part-of" = "shop-platform"
    }
  }
}

resource "kubernetes_config_map" "shop_config" {
  metadata {
    name      = "shop-api-config"
    namespace = kubernetes_namespace.shop.metadata[0].name
  }

  data = {
    LOG_LEVEL = "info"
    SERVICE   = "shop-api"
  }
}

resource "kubernetes_deployment" "shop_api" {
  metadata {
    name      = "shop-api"
    namespace = kubernetes_namespace.shop.metadata[0].name
    labels = {
      app = "shop-api"
    }
  }

  spec {
    replicas = var.shop_replicas

    selector {
      match_labels = {
        app = "shop-api"
      }
    }

    template {
      metadata {
        labels = {
          app = "shop-api"
        }
        annotations = {
          "prometheus.io/scrape" = "true"
          "prometheus.io/port"   = "8080"
          "prometheus.io/path"   = "/metrics"
        }
      }

      spec {
        container {
          name  = "shop-api"
          image = var.shop_image

          port {
            container_port = 8080
            name           = "http"
          }

          env_from {
            config_map_ref {
              name = kubernetes_config_map.shop_config.metadata[0].name
            }
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "256Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/health"
              port = 8080
            }
            initial_delay_seconds = 10
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/ready"
              port = 8080
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }
  }

  depends_on = [
    kind_cluster.shop,
    helm_release.metrics_server,
  ]
}

resource "kubernetes_service" "shop_api" {
  metadata {
    name      = "shop-api"
    namespace = kubernetes_namespace.shop.metadata[0].name
    labels = {
      app = "shop-api"
    }
  }

  spec {
    selector = {
      app = "shop-api"
    }

    port {
      name        = "http"
      port        = 80
      target_port = 8080
    }

    type = "ClusterIP"
  }
}

resource "kubernetes_horizontal_pod_autoscaler_v2" "shop_api" {
  metadata {
    name      = "shop-api"
    namespace = kubernetes_namespace.shop.metadata[0].name
  }

  spec {
    scale_target_ref {
      api_version = "apps/v1"
      kind        = "Deployment"
      name        = kubernetes_deployment.shop_api.metadata[0].name
    }

    min_replicas = var.hpa_min_replicas
    max_replicas = var.hpa_max_replicas

    metric {
      type = "Resource"
      resource {
        name = "cpu"
        target {
          type                = "Utilization"
          average_utilization = var.hpa_cpu_target_percent
        }
      }
    }

    behavior {
      scale_up {
        stabilization_window_seconds = 0
        select_policy                = "Max"
        policy {
          type           = "Percent"
          value          = 100
          period_seconds = 15
        }
        policy {
          type           = "Pods"
          value          = 2
          period_seconds = 15
        }
      }
      scale_down {
        stabilization_window_seconds = 60
        select_policy                = "Min"
        policy {
          type           = "Percent"
          value          = 50
          period_seconds = 60
        }
      }
    }
  }
}

resource "kubernetes_ingress_v1" "shop_api" {
  metadata {
    name      = "shop-api"
    namespace = kubernetes_namespace.shop.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class" = "nginx"
    }
  }

  spec {
    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.shop_api.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.ingress_nginx]
}
