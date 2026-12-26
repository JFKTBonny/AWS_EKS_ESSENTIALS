# User Access with the aws-auth ConfigMap

Giving IAM users access to a cluster through the `aws-auth` ConfigMap: IAM authenticates the user, and Kubernetes RBAC authorizes them. AWS has deprecated this method in favor of [access entries](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/access-entries-and-policy-association).

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster using the `API_AND_CONFIG_MAP` authentication mode
- VPC CNI add-on with prefix delegation, and the kube-proxy add-on

| Setting | Value |
|---|---|
| Cluster name | `public-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 1 (max 2), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `controlplane/eks.tf` | Cluster and authentication mode |
| `policy.json` | IAM policy allowing `eks:DescribeCluster` |
| `readonly-binding.yml` | Read-only ClusterRole bound to the user `alice` |
| `pod/deployment.yml` | 30-replica nginx deployment |
| `script.sh` | Reference commands for creating and mapping `alice` |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Install [eksctl](https://eksctl.io/installation/).

## Deploy

```bash
git switch aws-auth-cm-authentication
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create the IAM user and let them describe the cluster

```bash
aws iam create-user --user-name alice
aws iam create-policy --policy-name eks-describe-policy --policy-document file://policy.json
aws iam attach-user-policy --user-name alice \
  --policy-arn arn:aws:iam::<ACCOUNT_ID>:policy/eks-describe-policy
aws iam create-access-key --user-name alice
```

### 2. Save those keys as an `alice` CLI profile, then map the user without granting any group

```bash
eksctl create iamidentitymapping \
  --region us-east-1 \
  --cluster public-endpoint-cluster \
  --arn arn:aws:iam::<ACCOUNT_ID>:user/alice \
  --username alice \
  --no-duplicate-arns
```

### 3. Grant read-only access and test it

```bash
kubectl apply -f readonly-binding.yml
kubectl auth can-i list pods --as alice     # yes
kubectl auth can-i delete pods --as alice   # no
```

## Good to know

- `readonly-binding.yml` lists `deployment` instead of `deployments`, so `alice` can't read Deployments until that's corrected.
- `script.sh` maps `alice` to `system:masters`, which is full admin and overrides the read-only role. Use one or the other.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws iam list-access-keys --user-name alice
aws iam delete-access-key --user-name alice --access-key-id <ACCESS_KEY_ID>
aws iam detach-user-policy --user-name alice \
  --policy-arn arn:aws:iam::<ACCOUNT_ID>:policy/eks-describe-policy
aws iam delete-user --user-name alice
aws iam delete-policy --policy-arn arn:aws:iam::<ACCOUNT_ID>:policy/eks-describe-policy

terraform destroy
```

## Related labs

- [`endpoint-private-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-private-access-cluster): Private API endpoint, reached through a bastion host
- [`endpoint-hybrid-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-hybrid-access-cluster): Private and public endpoints, with public access limited by IP
- [`access-entries-and-policy-association`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/access-entries-and-policy-association): User access with EKS access entries and policies
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
