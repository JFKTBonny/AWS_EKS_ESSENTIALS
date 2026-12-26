# Kubernetes Architecture

An introduction to how Kubernetes works, using a live EKS cluster to look at the control plane, the worker nodes and the add-ons.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with a public endpoint
- Small node group in private subnets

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
| `notes.txt` | Kubernetes benefits, control plane and node components |
| `pod/deployment.yml` | Sample nginx deployment |
| `clusterinfo.dump` | Saved output of `kubectl cluster-info dump` |
| `metrics` | Saved API server metrics |
| `script.sh` | Reference commands |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch kubernetes
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Inspect the cluster

```bash
kubectl get nodes -o wide
kubectl get pods -n kube-system
kubectl get serviceaccounts -n kube-system
kubectl get --raw='/readyz?verbose'
```

### 2. Look at the kubelet and node details

```bash
kubectl describe nodes
```

### 3. Capture your own cluster dump and metrics

```bash
kubectl cluster-info dump > my-clusterinfo.dump
kubectl get --raw /metrics > my-metrics
```

## Good to know

- `kubectl get componentstatus`, used in the notes, is deprecated. Prefer the `/readyz` check above.
- Cluster dumps can contain sensitive details. Review them before committing.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
terraform destroy
```

## Related labs

- [`pod-object`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-object): Pods, namespaces, labels, QoS, taints and tolerations
- [`running-apps-k8s`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/running-apps-k8s): Running images from Amazon ECR
- [`eks-IP-address-management`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/eks-IP-address-management): Pod density, network interfaces and IP limits
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
