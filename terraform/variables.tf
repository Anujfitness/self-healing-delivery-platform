variable "cluster_name"   { default = "devops-lab" }
variable "kps_version"    { default = "61.3.2" }
variable "grafana_password" {
  default   = "admin123"
  sensitive = true
}
