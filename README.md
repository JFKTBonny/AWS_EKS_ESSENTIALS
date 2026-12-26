# Running Images from Amazon ECR

Storing a container image in a private Amazon ECR repository and running it on EKS. The nodes pull it using the `AmazonEC2ContainerRegistryReadOnly` policy on their IAM role.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- The same baseline cluster as `main`
- Node IAM role with read access to ECR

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
| `pods/pod-ecr.yml` | Pod that uses the private ECR image |
| `pods/blueapp.yaml` | Pod that uses the public image |
| `data-plane/nodes/iam.tf` | Node role, including ECR read access |
| `index.txt` | Sample HTML page |
| `notes.txt` | ECR commands and explanation |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).
- Install [Docker](https://docs.docker.com/get-docker/).

## Deploy

```bash
git switch running-apps-k8s
git restore --source=origin/main main.tf
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create the repository and log in

```bash
aws ecr create-repository --repository-name docker-images --region us-east-1

aws ecr get-login-password --region us-east-1 | docker login \
  --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com
```

### 2. Push an image (this copies the public sample, since the branch has no Dockerfile)

```bash
docker pull cloudmanly/eks:blueapp
docker tag cloudmanly/eks:blueapp \
  <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/docker-images:blueapp
docker push <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/docker-images:blueapp
```

### 3. Replace `ACCOUNTID` in `pods/pod-ecr.yml`, then run the pod

```bash
kubectl apply -f pods/pod-ecr.yml
kubectl get pod blueapp-pod
```

## Good to know

- **`main.tf` doesn't work as committed.** It points to `controlplane/` and `dataplane/`, but the folders are `control-plane/` and `data-plane/`. The deploy steps restore the working version from `main`.
- `script.sh` scales a deployment named `inflate`, which isn't in this branch.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws ecr delete-repository --repository-name docker-images --region us-east-1 --force

terraform destroy
```

## Related labs

- [`kubernetes`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/kubernetes): Kubernetes architecture and components
- [`pod-object`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-object): Pods, namespaces, labels, QoS, taints and tolerations
- [`eks-IP-address-management`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/eks-IP-address-management): Pod density, network interfaces and IP limits
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
