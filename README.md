# Karpenter

Launching right-sized EC2 instances directly when pods can't be scheduled, without Auto Scaling Groups. Compare it with [Cluster Autoscaler](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/cluster-autoscaler).

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster `karpenter-cluster` with the Pod Identity, CoreDNS, kube-proxy and VPC CNI add-ons
- IAM roles for the Karpenter controller and the nodes it launches
- Subnets and security group tagged for Karpenter discovery
- Small managed node group to run Karpenter itself

| Setting | Value |
|---|---|
| Cluster name | `karpenter-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 2 (max 10), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `script.sh` | Installs Karpenter with Helm |
| `deployment/nodepool.yml` | EC2NodeClass and NodePool |
| `deployment/inflate-app.yml` | Test workload that requests 1 CPU per pod |
| `control-plane/policy.tf` | Controller IAM policy |
| `control-plane/pod-id.tf` | Controller role and Pod Identity association |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Install [Helm](https://helm.sh/docs/intro/install/). The install script also calls `docker logout`.

## Deploy

```bash
git switch aws-Karpenter
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name karpenter-cluster
kubectl get nodes
```

## Try it

### 1. Install Karpenter

```bash
bash script.sh
kubectl get pods -n karpenter
```

### 2. Create the node pool

```bash
kubectl apply -f deployment/nodepool.yml
kubectl get nodepool,ec2nodeclass
```

### 3. Trigger a scale-up and watch Karpenter add nodes

```bash
kubectl apply -f deployment/inflate-app.yml
kubectl scale deployment inflate --replicas 5
kubectl get nodeclaims --watch
```

### 4. Scale down. Empty nodes are removed after about 30 seconds

```bash
kubectl scale deployment inflate --replicas 0
```

## Good to know

- `notes.txt` describes `Provisioner` and `ttlSecondsAfterEmpty`, which no longer exist. The manifests correctly use `NodePool` and `consolidateAfter`.
- `nodepool.yml` allows up to 1,000 CPUs. Lower the limit to control costs.
- Karpenter must support the cluster's Kubernetes version. See the [compatibility matrix](https://karpenter.sh/docs/upgrading/compatibility/).

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
# Do this while Karpenter is still running, so it can terminate its nodes
kubectl delete -f deployment/inflate-app.yml
kubectl delete nodepool default
kubectl get nodeclaims   # wait until none are left
kubectl delete ec2nodeclass default
helm uninstall karpenter -n karpenter

terraform destroy
```

## Related labs

- [`cluster-autoscaler`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/cluster-autoscaler): Node scaling through Auto Scaling Groups
- [`Pod-Monitoring`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Monitoring): Kubernetes Dashboard, K9s, Lens and kubefwd
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
