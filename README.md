# Cluster Autoscaler

Adding nodes when pods can't be scheduled, and removing them when they're no longer needed. Cluster Autoscaler does this by resizing the node group's Auto Scaling Group. Compare it with [Karpenter](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-Karpenter).

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster `autoscaler-cluster` with an OIDC provider
- IAM role that the autoscaler's service account assumes through IRSA
- Node group that can grow from 1 to 10 nodes

| Setting | Value |
|---|---|
| Cluster name | `autoscaler-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 1 (max 10), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `autoscalercontroller.yml` | Cluster Autoscaler deployment and its RBAC rules |
| `control-plane/oidc.tf` | OIDC provider, IAM role and policy |
| `data-plane/nodes/workers.tf` | Node group limits and discovery tags |
| `inflate-app.yml` | Test workload that requests 1 CPU per pod |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch cluster-autoscaler
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name autoscaler-cluster
kubectl get nodes
```

## Try it

### 1. Deploy the autoscaler with your account ID filled in

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
sed "s/ACCOUNTID/$ACCOUNT_ID/" autoscalercontroller.yml | kubectl apply -f -
kubectl -n kube-system rollout status deployment/cluster-autoscaler
```

### 2. Trigger a scale-up

```bash
kubectl apply -f inflate-app.yml
kubectl scale deployment inflate --replicas 5
kubectl get nodes --watch
```

### 3. Follow the autoscaler's decisions

```bash
kubectl -n kube-system logs -f deployment/cluster-autoscaler
```

### 4. Trigger a scale-down, which takes about 10 minutes by default

```bash
kubectl scale deployment inflate --replicas 0
```

## Good to know

- Keep the autoscaler's minor version the same as the cluster's Kubernetes version.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f inflate-app.yml

terraform destroy
```

## Related labs

- [`aws-Karpenter`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-Karpenter): Direct node provisioning with Karpenter
- [`Pod-Monitoring`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Monitoring): Kubernetes Dashboard, K9s, Lens and kubefwd
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
