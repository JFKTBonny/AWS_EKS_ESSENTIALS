# AWS Load Balancers

Exposing applications outside the cluster with Classic, Network and Application Load Balancers, using the AWS Load Balancer Controller.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with an OIDC provider and subnets tagged for load balancer discovery
- IAM role for the AWS Load Balancer Controller, assumed through IRSA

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
| `script.sh` | Installs the AWS Load Balancer Controller with Helm |
| `pods/clb.yml` | Classic Load Balancer example |
| `pods/nlb.yml` | Network Load Balancer example |
| `pods/alb.yml` | Application Load Balancer through an Ingress |
| `pods/test.yml` | nginx deployment behind an ALB |
| `controlplane/oidc.tf` | OIDC provider and the controller's IAM role |
| `iam_policy.json` | Controller IAM policy |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Install [Helm](https://helm.sh/docs/intro/install/).

## Deploy

```bash
git switch Load-Balancer
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create a Classic Load Balancer, which doesn't need the controller

```bash
kubectl apply -f pods/clb.yml
kubectl get service clb-svc
```

### 2. Install the controller

```bash
bash script.sh
kubectl get deployment -n kube-system aws-load-balancer-controller
```

### 3. Create a Network Load Balancer

```bash
kubectl apply -f pods/nlb.yml
kubectl get service nlb-svc
```

### 4. Create an Application Load Balancer

```bash
kubectl apply -f pods/alb.yml
kubectl get ingress ingress-alb
```

## Good to know

- Load balancers take a few minutes to become reachable after they get an address.
- `script.sh` turns off the controller's service webhook, so plain `LoadBalancer` services such as `clb.yml` still get a Classic Load Balancer.
- `iam_policy.json` follows the upstream policy, without the Secrets Manager permission used only for NLB QUIC encryption.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f pods/alb.yml -f pods/nlb.yml -f pods/clb.yml

terraform destroy
```

## Related labs

- [`Istio-Service-Mesh`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Istio-Service-Mesh): Istio ingress and blue/green traffic splitting
- [`Service-Mesh-vpc-Lattice`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Service-Mesh-vpc-Lattice): VPC Lattice with the Kubernetes Gateway API
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
