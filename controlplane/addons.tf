/*
resource "aws_eks_addon" "vpc_cni_addon" {
  cluster_name = var.cluster_name
  addon_name   = "vpc-cni"
  addon_version = "v1.23.3-eksbuild.2" 
   configuration_values = jsonencode({
     env = {
     ENABLE_PREFIX_DELEGATION = "true"
     WARM_PREFIX_TARGET = "1"
    }
  })
}

resource "aws_eks_addon" "kube_proxy_addon" {
 cluster_name =  var.cluster_name
  addon_name   = "kube-proxy"
  addon_version =  "v1.36.0-eksbuild.71" 
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}

resource "aws_eks_addon" "coredns_addon" {
 cluster_name =  var.cluster_name
  addon_name   = "coredns"
  addon_version =  "v1.14.7-eksbuild.42" 
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}
*/