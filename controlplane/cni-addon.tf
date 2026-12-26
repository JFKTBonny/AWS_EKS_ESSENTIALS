# resource "aws_eks_addon" "vpc_cni_addon" {
#    cluster_name = var.cluster_name
#    addon_name   = "vpc-cni"
#    addon_version = "v1.23.3-eksbuild.2"
#    configuration_values = jsonencode({
#      env = {
#      ENABLE_PREFIX_DELEGATION = "true"
#      WARM_PREFIX_TARGET = "1"
#     }
#   })
#   resolve_conflicts_on_create = "OVERWRITE"
#   resolve_conflicts_on_update = "OVERWRITE"
#   depends_on = [aws_eks_cluster.public_endpoint_cluster]
# }
