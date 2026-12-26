# Istio Service Mesh

Managing traffic between services with Istio. An ingress gateway receives requests and splits them 50/50 between a blue and a green version of an app.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster `istio-cluster` with subnets tagged for load balancers
- Security group rules for the mesh

| Setting | Value |
|---|---|
| Cluster name | `istio-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 2 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `istio/istio.sh` | Installs `istioctl` and Istio's demo profile |
| `istio/1-ns.yml` | Namespace `istions` with sidecar injection enabled |
| `istio/2-apps.yml` | Blue and green deployments and services |
| `istio/3-ingress.yml` | Gateway and VirtualService with the traffic split |
| `Useful.txt` | How the ingress gateway works |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch Istio-Service-Mesh
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name istio-cluster
kubectl get nodes
```

## Try it

### 1. Install Istio

```bash
kubectl create namespace istio-system
bash istio/istio.sh
kubectl get pods -n istio-system
```

### 2. Deploy the apps and routing

```bash
kubectl apply -f istio/1-ns.yml
kubectl apply -f istio/2-apps.yml
kubectl apply -f istio/3-ingress.yml
kubectl get pods -n istions
```

### 3. Send requests and watch them alternate between versions

```bash
GATEWAY=$(kubectl get svc istio-ingressgateway -n istio-system \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
for i in $(seq 1 10); do curl -s "http://$GATEWAY/"; echo; done
```

## Good to know

- `istio.sh` deletes the `istio-system` namespace before recreating it, and stops if it doesn't exist. That's why the steps create it first. Don't run it against an Istio installation you want to keep.
- The demo profile is for learning, not production.
- The App Mesh resources in `control-plane/` are commented out and unused.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f istio/3-ingress.yml -f istio/2-apps.yml
istioctl uninstall --purge -y
kubectl delete namespace istio-system

terraform destroy
```

## Related labs

- [`Load-Balancer`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Load-Balancer): Classic, Network and Application Load Balancers
- [`Service-Mesh-vpc-Lattice`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Service-Mesh-vpc-Lattice): VPC Lattice with the Kubernetes Gateway API
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
