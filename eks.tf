resource "aws_eks_cluster" "eks" {
  name = local.cluster_name
  version = var.eks_version
  role_arn = aws_iam_role.eks.arn
  vpc_config {
    endpoint_private_access = true
    endpoint_public_access = true
    public_access_cidrs = var.eks_public_access_cidrs
    subnet_ids = [aws_subnet.private_zone1.id, aws_subnet.private_zone2.id]
  }
  depends_on = [aws_iam_role_policy_attachment.eks]
}
resource "aws_eks_node_group" "nodes" {
  cluster_name = aws_eks_cluster.eks.name
  node_group_name = "${local.cluster_name}-nodes"
  node_role_arn = aws_iam_role.nodes.arn
  subnet_ids = [aws_subnet.private_zone1.id, aws_subnet.private_zone2.id]
  instance_types = [var.node_instance_type]
  scaling_config {
    desired_size = var.node_desired_size
    min_size = var.node_min_size
    max_size = var.node_max_size
  }
  depends_on = [aws_iam_role_policy_attachment.nodes_worker, aws_iam_role_policy_attachment.nodes_ecr, aws_route_table_association.private_zone1, aws_route_table_association.private_zone2]
}
resource "aws_eks_addon" "vpc_cni" {
  cluster_name = aws_eks_cluster.eks.name
  addon_name = "vpc-cni"
  pod_identity_association {
    role_arn = aws_iam_role.cni.arn
    service_account = "aws-node"
  }
  depends_on = [aws_eks_node_group.nodes, aws_iam_role_policy_attachment.cni, aws_eks_addon.pod_identity_agent]
}
resource "aws_eks_addon" "coredns" {
  cluster_name = aws_eks_cluster.eks.name
  addon_name = "coredns"
  depends_on = [aws_eks_node_group.nodes]
}
resource "aws_eks_addon" "kube_proxy" {
  cluster_name = aws_eks_cluster.eks.name
  addon_name = "kube-proxy"
  depends_on = [aws_eks_node_group.nodes]
}
resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name = aws_eks_cluster.eks.name
  addon_name = "eks-pod-identity-agent"
  depends_on = [aws_eks_node_group.nodes]
}
resource "aws_eks_pod_identity_association" "backend" {
  cluster_name = aws_eks_cluster.eks.name
  namespace = "app"
  service_account = "backend"
  role_arn = aws_iam_role.backend.arn
  depends_on = [aws_iam_role_policy_attachment.backend_secrets, aws_eks_addon.pod_identity_agent]
}
