# Hybrid Endpoint Access

An EKS cluster with both private and public API endpoints. Traffic inside the VPC stays private, while public access is limited to an allowed IP range, such as an external CI/CD server.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with both endpoints enabled and `public_access_cidrs` set
- Dedicated subnets for the cluster network interfaces
- Ubuntu bastion host in a public subnet, plus an SSH key pair saved as `key.pem`
- IAM role `EKSClusterCreatorRole`, which the IAM user `joyce` can assume

| Setting | Value |
|---|---|
| Cluster name | `hybrid-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `joyce-role` |
| Nodes | 2 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `control-plane/eks.tf` | Endpoint settings and the public IP allowlist |
| `bastion/` | Bastion host, key pair and security group |
| `iam-role/` | Cluster creator role, trust policy and describe-cluster policy |
| `scripts/bootstrap-bastion.sh` | Installs and configures the AWS CLI and kubectl on the bastion |
| `pod/blueapp.yml` | Sample pod |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Create the IAM user `joyce`, or change the user name in `iam-role/main.tf`.
- Set up two AWS CLI profiles: `default`, which creates the role, and `joyce-role`, which assumes `EKSClusterCreatorRole`.
- Fill in the placeholders in `scripts/bootstrap-bastion.sh`, including `ACCOUNTID`. **Never commit that file with real keys.**

## Deploy

```bash
git switch endpoint-hybrid-access-cluster
export TF_VAR_admin_cidr="$(curl -s https://checkip.amazonaws.com)/32"
terraform init
terraform apply -target=module.iam_role
terraform apply
```

Setting `TF_VAR_admin_cidr` limits outside access to your current public IP address. The first `apply` creates the IAM role that the rest of the configuration uses.

## Try it

### 1. From your allowed IP, check access over the public endpoint

```bash
aws eks update-kubeconfig --region us-east-1 --profile joyce-role --name hybrid-endpoint-cluster
kubectl auth can-i list nodes
kubectl get nodes
kubectl apply -f pod/blueapp.yml
```

### 2. Connect to the bastion and repeat the check over the private endpoint

```bash
ssh -i key.pem -o IdentitiesOnly=yes ubuntu@$(terraform output -raw bastion_public_ip)
```

## Good to know

- `iam-role/` attaches `AdministratorAccess` to the creator role. Narrow it for real use.
- Access is limited to the IP address you had when you ran `terraform apply`. If it changes, set `TF_VAR_admin_cidr` again and re-apply.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
terraform destroy
```

## Related labs

- [`endpoint-private-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-private-access-cluster): Private API endpoint, reached through a bastion host
- [`aws-auth-cm-authentication`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-auth-cm-authentication): User access with the older `aws-auth` ConfigMap
- [`access-entries-and-policy-association`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/access-entries-and-policy-association): User access with EKS access entries and policies
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
