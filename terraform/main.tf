resource "kind_cluster" "this" {
  name           = var.cluster_name
  wait_for_ready = true

  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"

    node {
      role = "control-plane"
      extra_port_mappings {
        container_port = 30080
        host_port      = 8080
      }
      extra_port_mappings {
        container_port = 30030
        host_port      = 3000
      }
      extra_port_mappings {
        container_port = 30090
        host_port      = 9090
      }
    }
    node { role = "worker" }
    node { role = "worker" }
  }
}

locals {
  host = kind_cluster.this.endpoint
  ca   = kind_cluster.this.cluster_ca_certificate
  cert = kind_cluster.this.client_certificate
  key  = kind_cluster.this.client_key
}

provider "kubernetes" {
  host                   = local.host
  cluster_ca_certificate = local.ca
  client_certificate     = local.cert
  client_key             = local.key
}

provider "helm" {
  kubernetes {
    host                   = local.host
    cluster_ca_certificate = local.ca
    client_certificate     = local.cert
    client_key             = local.key
  }
}

resource "kubernetes_namespace" "monitoring" {
  metadata { name = "monitoring" }
}

resource "helm_release" "kps" {
  name       = "kps"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = var.kps_version
  timeout    = 900

  values = [yamlencode({
    grafana = {
      adminPassword = var.grafana_password
      service       = { type = "NodePort", nodePort = 30030 }
      sidecar       = { dashboards = { enabled = true, label = "grafana_dashboard" } }
    }
    prometheus = {
      service = { type = "NodePort", nodePort = 30090 }
      prometheusSpec = {
        serviceMonitorSelectorNilUsesHelmValues = false
        ruleSelectorNilUsesHelmValues           = false
      }
    }
  })]
}

resource "kubernetes_config_map" "dashboard" {
  metadata {
    name      = "devops-app-dashboard"
    namespace = kubernetes_namespace.monitoring.metadata[0].name
    labels    = { grafana_dashboard = "1" }
  }
  data = { "devops-app.json" = file("${path.module}/../monitoring/grafana-dashboard.json") }
  depends_on = [helm_release.kps]
}
