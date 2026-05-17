resource "helm_release" "kube_prometheus_stack" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "67.5.0"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name

  values = [
    templatefile("${path.module}/../monitoring/prometheus-stack-values.yaml", {
      grafana_admin_password = var.grafana_admin_password
      shop_namespace         = var.namespace
    }),
    file("${path.module}/../monitoring/helm-prometheus-extras.yaml"),
  ]

  depends_on = [
    kubernetes_namespace.monitoring,
    kind_cluster.shop,
  ]
}

resource "kubernetes_config_map" "grafana_dashboard" {
  metadata {
    name      = "shop-sli-dashboard"
    namespace = kubernetes_namespace.monitoring.metadata[0].name
    labels = {
      grafana_dashboard = "1"
    }
  }

  data = {
    "shop-sli.json" = file("${path.module}/../monitoring/grafana/shop-sli-dashboard.json")
  }

  depends_on = [helm_release.kube_prometheus_stack]
}
