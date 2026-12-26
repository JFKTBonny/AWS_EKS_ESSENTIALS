# IP Address Management and Pod Density

Why a node runs out of room for pods. With the default VPC CNI settings, each pod uses a VPC IP address, so the instance type's network interfaces cap the number of pods per node.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with a public endpoint
- One `t3.small` node, kept small so that you hit the limit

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
| `notes.txt` | Pod density formula and a worked example |
| `troubleshoot.txt` | Diagnosing and fixing `Too many pods` |
| `pod/deployment.yml` | Nine-replica nginx deployment |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch eks-IP-address-management
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Look up the instance limits

```bash
aws ec2 describe-instance-types --region us-east-1 \
  --instance-types t3.small \
  --query 'InstanceTypes[].{ENIs:NetworkInfo.MaximumNetworkInterfaces,IPv4PerENI:NetworkInfo.Ipv4AddressesPerInterface}' \
  --output table
```

### 2. Compare that with what the node reports. The formula is `ENIs × (IPv4 per ENI − 1) + 2`, which gives 11 for a `t3.small`

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,MAXPODS:.status.allocatable.pods
```

### 3. Exceed the limit and see why pods stay pending

```bash
kubectl apply -f pod/deployment.yml
kubectl get pods -o wide
kubectl get events --field-selector reason=FailedScheduling
```

## Good to know

- System pods count toward the limit too, so fewer than 11 are available to your workload.
- Fixes to try: add nodes, use a larger instance type, or enable prefix delegation on the VPC CNI add-on.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
terraform destroy
```

## Related labs

- [`kubernetes`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/kubernetes): Kubernetes architecture and components
- [`pod-object`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-object): Pods, namespaces, labels, QoS, taints and tolerations
- [`running-apps-k8s`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/running-apps-k8s): Running images from Amazon ECR
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
