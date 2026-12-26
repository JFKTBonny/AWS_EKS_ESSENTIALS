# Access Entries and Access Policies

The current way to manage EKS user access. You register an IAM principal as an access entry, then attach an EKS access policy or a Kubernetes group. It replaces the [`aws-auth` ConfigMap](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-auth-cm-authentication).

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster using the `API_AND_CONFIG_MAP` authentication mode, which supports access entries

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
| `eks-describe-policy.json` | IAM policy for describing clusters and node groups |
| `clusterrole.yaml` | Custom read-only ClusterRole |
| `script.sh` | Reference commands for access entries |
| `notes.txt` | Built-in access policies and authentication modes |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Create an IAM user named `alice`, attach `eks-describe-policy.json` as a policy, and set up an `alice` CLI profile.

## Deploy

```bash
git switch access-entries-and-policy-association
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create an access entry and grant cluster admin

```bash
aws eks list-access-policies --output table

aws eks create-access-entry \
  --cluster-name public-endpoint-cluster \
  --principal-arn arn:aws:iam::<ACCOUNT_ID>:user/alice

aws eks associate-access-policy \
  --cluster-name public-endpoint-cluster \
  --principal-arn arn:aws:iam::<ACCOUNT_ID>:user/alice \
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy \
  --access-scope type=cluster
```

### 2. Revoke it

```bash
aws eks disassociate-access-policy \
  --cluster-name public-endpoint-cluster \
  --principal-arn arn:aws:iam::<ACCOUNT_ID>:user/alice \
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy
```

### 3. Grant custom read-only access through a Kubernetes group instead

```bash
kubectl apply -f clusterrole.yaml
kubectl create clusterrolebinding readonly \
  --clusterrole=readonly-role --group=readonly-group

aws eks update-access-entry \
  --cluster-name public-endpoint-cluster \
  --principal-arn arn:aws:iam::<ACCOUNT_ID>:user/alice \
  --kubernetes-groups readonly-group
```

## Good to know

- `clusterrole.yaml` lists `deployment` instead of `deployments`, so the role can't read Deployments until that's corrected.
- `script.sh` contains a hardcoded account ID in the `delete-access-entry` command.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws eks delete-access-entry \
  --cluster-name public-endpoint-cluster \
  --principal-arn arn:aws:iam::<ACCOUNT_ID>:user/alice

terraform destroy
```

## Related labs

- [`endpoint-private-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-private-access-cluster): Private API endpoint, reached through a bastion host
- [`endpoint-hybrid-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-hybrid-access-cluster): Private and public endpoints, with public access limited by IP
- [`aws-auth-cm-authentication`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-auth-cm-authentication): User access with the older `aws-auth` ConfigMap
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
