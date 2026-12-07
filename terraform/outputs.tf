output "vpc_id" {
  description = "Provisioned VPC ID"
  value       = module.vpc.vpc_id
}

output "eks_cluster_endpoint" {
  description = "EKS Control Plane API Endpoint"
  value       = module.eks.cluster_endpoint
}
