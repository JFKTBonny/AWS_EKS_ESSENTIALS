# Private Endpoint Access

An EKS cluster whose API server is reachable only from inside the VPC. You administer it from a bastion host, using an IAM role that a user assumes for temporary credentials.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with the public endpoint disabled and the private endpoint enabled
- Dedicated subnets for the cluster network interfaces, separate from the node subnets
- Ubuntu bastion host in a public subnet, plus an SSH key pair saved as `key.pem`
- IAM role `EKSClusterCreatorRole`, which the IAM user `joyce` can assume

| Setting | Value |
|---|---|
| Cluster name | `private-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `joyce-role` |
| Nodes | 2 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `control-plane/` | Private cluster and additional security group |
| `bastion/` | Bastion host, key pair and security group |
| `iam-role/` | Cluster creator role and its trust policy |
| `scripts/bootstrap-bastion.sh` | Installs and configures the AWS CLI and kubectl on the bastion |
| `pod/blueapp.yml` | Sample pod, copied to the bastion |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- In `bastion/output.tf`, change `aws_instance.instances.public_` to `aws_instance.instances.public_ip`. Terraform fails until you correct this typo.
- Create the IAM user `joyce`, or change the user name in `iam-role/main.tf`.
- Replace the hardcoded account ID in `iam-role/main.tf` with yours.
- Set up two AWS CLI profiles: `default`, which creates the role, and `joyce-role`, which assumes `EKSClusterCreatorRole`.
- Fill in the placeholders in `scripts/bootstrap-bastion.sh`, including `${ACCOUNT ID}`. **Never commit that file with real keys.**

## Deploy

```bash
git switch endpoint-private-access-cluster
touch key.pem   # placeholder, replaced by the first apply
terraform init
terraform apply -target=module.iam_role -target=module.instance.local_file.exam-key
terraform apply
```

The first `apply` creates the IAM role and `key.pem`, which the rest of the configuration depends on.

## Try it

### 1. Connect to the bastion

```bash
ssh -i key.pem -o IdentitiesOnly=yes ubuntu@$(terraform output -raw bastion-public_ip)
```

### 2. On the bastion, check access and run the sample pod

```bash
kubectl get nodes
kubectl auth can-i "*" "*"
kubectl apply -f blueapp.yml
kubectl get pod blueapp-pod
```

## Good to know

- `iam-role/` attaches `AdministratorAccess` to the creator role. Narrow it for real use.
- The bastion accepts SSH from `0.0.0.0/0`. Restrict it to your IP in `bastion/variables.tf`.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
terraform destroy
```

## Related labs

- [`endpoint-hybrid-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-hybrid-access-cluster): Private and public endpoints, with public access limited by IP
- [`aws-auth-cm-authentication`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-auth-cm-authentication): User access with the older `aws-auth` ConfigMap
- [`access-entries-and-policy-association`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/access-entries-and-policy-association): User access with EKS access entries and policies
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
