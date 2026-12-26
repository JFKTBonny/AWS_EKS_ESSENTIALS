# AWS Load Balancers

Exposing applications outside the cluster with Classic, Network and Application Load Balancers, using the AWS Load Balancer Controller.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with subnets tagged for load balancer discovery
- IAM policy for the AWS Load Balancer Controller, attached to the node role
- Node group with an IMDS hop limit of 2, so the controller can use the node role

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
| `dataplane/nodes/policy.tf` | Controller IAM policy |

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

### 1. Try the Classic Load Balancer first, before installing the controller

```bash
kubectl apply -f pods/clb.yml
kubectl get service blueapp-svc
kubectl delete -f pods/clb.yml
```

### 2. Install the controller

```bash
bash script.sh
kubectl get deployment -n kube-system aws-load-balancer-controller
```

### 3. Create an ALB and get its address

```bash
kubectl apply -f pods/alb.yml
kubectl get ingress ingress-alb
```

## Good to know

- Recent controller versions take over new `LoadBalancer` services, so `clb.yml` may create an NLB once the controller is installed.
- In `pods/nlb.yml`, the load balancer annotations are on the Pod. Move them to the Service, or they have no effect.
- The manifests reuse the names `blueapp-pod` and `blueapp-svc`. Delete one before applying the next.
- The OIDC role in `controlplane/oidc.tf` has no policy and isn't linked to the service account. The controller uses the node role instead.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f pods/alb.yml

terraform destroy
```

## Related labs

- [`Istio-Service-Mesh`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Istio-Service-Mesh): Istio ingress and blue/green traffic splitting
- [`Service-Mesh-vpc-Lattice`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Service-Mesh-vpc-Lattice): VPC Lattice with the Kubernetes Gateway API
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
