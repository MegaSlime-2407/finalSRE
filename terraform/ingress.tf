resource "helm_release" "ingress_nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.11.3"
  namespace  = "ingress-nginx"

  create_namespace = true
  timeout          = 600
  wait             = true

  values = [
    file("${path.module}/../monitoring/ingress-nginx-kind-values.yaml"),
  ]

  depends_on = [kind_cluster.shop]
}
