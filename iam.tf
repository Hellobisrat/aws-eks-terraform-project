data "aws_iam_policy_document" "eks_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { type = "Service"
    identifiers = ["eks.amazonaws.com"]
  }
  }
}
resource "aws_iam_role" "eks" {
  name = "${local.cluster_name}-eks-cluster"
  assume_role_policy = data.aws_iam_policy_document.eks_assume.json
}
resource "aws_iam_role_policy_attachment" "eks" {
  role = aws_iam_role.eks.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}
data "aws_iam_policy_document" "nodes_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { type = "Service"
    identifiers = ["ec2.amazonaws.com"]
  }
  }
}
resource "aws_iam_role" "nodes" {
  name = "${local.cluster_name}-eks-nodes"
  assume_role_policy = data.aws_iam_policy_document.nodes_assume.json
}
resource "aws_iam_role_policy_attachment" "nodes_worker" {
  role = aws_iam_role.nodes.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}
resource "aws_iam_role_policy_attachment" "nodes_ecr" {
  role = aws_iam_role.nodes.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}
# VPC CNI gets its own Pod Identity role, not node-wide permissions.
data "aws_iam_policy_document" "pod_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals { type = "Service"
    identifiers = ["pods.eks.amazonaws.com"]
  }
  }
}
resource "aws_iam_role" "cni" {
  name = "${local.cluster_name}-cni"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}
resource "aws_iam_role_policy_attachment" "cni" {
  role = aws_iam_role.cni.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}
resource "aws_iam_role" "backend" {
  name = "${local.cluster_name}-backend"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}
resource "aws_iam_policy" "backend_secrets" {
  name = "${local.cluster_name}-backend-secrets"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = ["secretsmanager:GetSecretValue"]
      Resource = aws_db_instance.postgres.master_user_secret[0].secret_arn
    }]
  })
}
resource "aws_iam_role_policy_attachment" "backend_secrets" {
  role = aws_iam_role.backend.name
  policy_arn = aws_iam_policy.backend_secrets.arn
}
