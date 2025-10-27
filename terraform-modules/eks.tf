module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.6.1"

  name               = "cluster-aquarela"
  kubernetes_version = "1.34"

  enable_cluster_creator_admin_permissions = true

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets
  
  endpoint_private_access = true
  endpoint_public_access = true
  endpoint_public_access_cidrs = ["179.218.152.3/32"]

  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"

      min_size     = 1
      max_size     = 3
      desired_size = 2
    }
  }

  access_entries = {
    desafio_aquarela = {
      principal_arn = aws_iam_user.desafio_aquarela.arn

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  tags = {
    Terraform   = "true"
    Project     = "desafio-aquarela"
    Environment = "lab"
  }
}
