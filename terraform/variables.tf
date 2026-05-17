variable "cluster_name" {
  description = "Name of the local kind Kubernetes cluster"
  type        = string
  default     = "shop-prr"
}

variable "namespace" {
  description = "Kubernetes namespace for the shop platform"
  type        = string
  default     = "shop"
}

variable "monitoring_namespace" {
  description = "Kubernetes namespace for observability stack"
  type        = string
  default     = "monitoring"
}

variable "shop_image" {
  description = "Container image for ShopAPI"
  type        = string
  default     = "ghcr.io/placeholder/shop-api:latest"
}

variable "shop_replicas" {
  description = "Initial replica count for ShopAPI"
  type        = number
  default     = 2
}

variable "hpa_min_replicas" {
  description = "Minimum replicas for HPA"
  type        = number
  default     = 2
}

variable "hpa_max_replicas" {
  description = "Maximum replicas for HPA"
  type        = number
  default     = 8
}

variable "hpa_cpu_target_percent" {
  description = "Target CPU utilization for HPA"
  type        = number
  default     = 60
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  sensitive   = true
  default     = "changeme-prr"
}

variable "kind_worker_nodes" {
  description = "Number of kind worker nodes"
  type        = number
  default     = 2
}
