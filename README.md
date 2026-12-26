# Amazon VPC Lattice

Connecting services with Amazon VPC Lattice, AWS's managed service networking layer, through the Kubernetes Gateway API. It needs no sidecar proxies.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster `lattice-cluster` with the VPC CNI and Pod Identity add-ons
- IAM role for the AWS Gateway API Controller, linked through Pod Identity
- Node group configured for up to 120 pods per node

| Setting | Value |
|---|---|
| Cluster name | `lattice-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 2 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `1-scripts/` | Numbered scripts: controller, service network, services and testing |
| `2-color-services/` | GatewayClass, Gateway, HTTPRoute and the blue and green apps |
| `data-plane/nodes/pod-identity.tf` | Controller IAM role and association |
| `data-plane/nodes/user-data.sh` | Node configuration for Amazon Linux 2023 |
| `graph.txt` | Architecture diagram and flow |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Install [Helm](https://helm.sh/docs/intro/install/) and [jq](https://jqlang.org/download/).

## Deploy

```bash
git switch Service-Mesh-vpc-Lattice
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name lattice-cluster
kubectl get nodes
```

## Try it

### 1. Install the controller and create the service network

```bash
bash 1-scripts/1-install-controller.sh
bash 1-scripts/2-create-vpc-lattice.sh
```

### 2. Deploy the gateway, route and apps

```bash
bash 1-scripts/3-create-service.sh
kubectl get gateway,httproute
```

### 3. Wait about five minutes, then test from inside the cluster

```bash
bash 1-scripts/4-testing.sh
```

## Good to know

- If `kubectl get gateway` reports an unknown resource type, install the [Gateway API CRDs](https://gateway-api.sigs.k8s.io/guides/) and run step 2 again.
- The controller is pinned to v1.0.7. Check that it supports your Kubernetes version.
- The first script deletes and recreates the controller's namespace each time it runs.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f 2-color-services/

# Remove the VPC association, wait for it to finish, then delete the network
aws vpc-lattice list-service-networks --region us-east-1
aws vpc-lattice list-service-network-vpc-associations --region us-east-1 \
  --service-network-identifier <SERVICE_NETWORK_ID>
aws vpc-lattice delete-service-network-vpc-association --region us-east-1 \
  --service-network-vpc-association-identifier <ASSOCIATION_ID>
aws vpc-lattice delete-service-network --region us-east-1 \
  --service-network-identifier <SERVICE_NETWORK_ID>

terraform destroy
```

## Related labs

- [`Load-Balancer`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Load-Balancer): Classic, Network and Application Load Balancers
- [`Istio-Service-Mesh`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Istio-Service-Mesh): Istio ingress and blue/green traffic splitting
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
