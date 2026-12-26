# Pods

The pod, the smallest unit you can deploy in Kubernetes. The notes also cover namespaces, labels, annotations, pod status, QoS classes, node selectors, taints, tolerations and events.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- The same baseline cluster as `main`: public endpoint, with nodes in private subnets

| Setting | Value |
|---|---|
| Cluster name | `public-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 2 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `notes.txt` | Detailed notes on pods and scheduling |
| `pods/blueapp.yaml` | Sample pod manifest |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch pod-object
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create and inspect a pod

```bash
kubectl apply -f pods/blueapp.yaml
kubectl get pod blueapp-pod --show-labels
kubectl describe pod blueapp-pod
kubectl events --for pod/blueapp-pod
```

### 2. Check its QoS class

```bash
kubectl get pod blueapp-pod -o jsonpath='{.status.qosClass}{"\n"}'
```

### 3. Open the app at <http://localhost:8080>

```bash
kubectl port-forward pod/blueapp-pod 8080:8080
```

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
terraform destroy
```

## Related labs

- [`kubernetes`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/kubernetes): Kubernetes architecture and components
- [`running-apps-k8s`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/running-apps-k8s): Running images from Amazon ECR
- [`eks-IP-address-management`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/eks-IP-address-management): Pod density, network interfaces and IP limits
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
