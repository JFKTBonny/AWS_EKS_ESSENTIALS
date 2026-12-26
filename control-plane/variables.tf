
variable "cluster_name" {
   default = "hybrid-endpoint-cluster"
}
variable "cluster_version" {
  default = "1.36"
}
variable "eni_subnet_ids" {}
variable "vpc_id" {}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public API endpoint"
  type        = list(string)
}
