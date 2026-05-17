output "cluster_name" {
  description = "Kind cluster name"
  value       = kind_cluster.shop.name
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = kind_cluster.shop.endpoint
  sensitive   = true
}

output "shop_api_url" {
  description = "Shop API URL inside the cluster"
  value       = "http://shop-api.${var.namespace}.svc.cluster.local"
}

output "shop_ingress_host_port" {
  description = "Shop API via kind ingress port mapping"
  value       = "http://localhost:8080"
}

output "grafana_url" {
  description = "Port-forward Grafana: kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80"
  value       = "http://localhost:3000 (after port-forward)"
}

output "prometheus_url" {
  description = "Port-forward Prometheus: kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090"
  value       = "http://localhost:9090 (after port-forward)"
}

output "alertmanager_url" {
  description = "Port-forward Alertmanager: kubectl port-forward -n monitoring svc/kube-prometheus-stack-alertmanager 9093:9093"
  value       = "http://localhost:9093 (after port-forward)"
}

output "kubeconfig_path" {
  description = "Path to generated kubeconfig"
  value       = kind_cluster.shop.kubeconfig_path
}
