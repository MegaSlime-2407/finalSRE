provider "kind" {}

provider "kubernetes" {
  host                   = kind_cluster.shop.endpoint
  cluster_ca_certificate = kind_cluster.shop.cluster_ca_certificate
  client_certificate     = kind_cluster.shop.client_certificate
  client_key             = kind_cluster.shop.client_key
}

provider "helm" {
  kubernetes {
    host                   = kind_cluster.shop.endpoint
    cluster_ca_certificate = kind_cluster.shop.cluster_ca_certificate
    client_certificate     = kind_cluster.shop.client_certificate
    client_key             = kind_cluster.shop.client_key
  }
}
