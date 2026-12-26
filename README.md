# Cluster Monitoring Tools

Tools for seeing what's running in a cluster: the Kubernetes Dashboard, K9s, Lens and kubefwd, which forwards many services to your machine at once.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- The same baseline cluster as `main`, plus the VPC CNI add-on with prefix delegation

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
| `pods/k8s-dashboard.yml` | Kubernetes Dashboard v2.7.0 and an admin service account |
| `pods/deployment.yml` | nginx deployment and service |
| `pods/blueapp.yml` | Sample pod |
| `notes.txt` | Overview of monitoring tools |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch Pod-Monitoring
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Deploy sample workloads

```bash
kubectl apply -f pods/deployment.yml -f pods/blueapp.yml
```

### 2. Deploy the dashboard and create a login token

```bash
kubectl apply -f pods/k8s-dashboard.yml
kubectl -n kubernetes-dashboard create token admin-user
```

### 3. Open <https://localhost:8443>, accept the self-signed certificate and paste the token

```bash
kubectl -n kubernetes-dashboard port-forward service/kubernetes-dashboard 8443:443
```

### 4. Or explore from the terminal with [K9s](https://k9scli.io/)

```bash
k9s
```

### 5. Forward every service in a namespace with [kubefwd](https://github.com/txn2/kubefwd)

```bash
sudo -E kubefwd svc -n default
```

## Good to know

- The dashboard's `admin-user` has full cluster admin rights. Don't expose the dashboard publicly.
- The `my-nginx` service selects `run: my-nginx`, but the pods are labeled `app: nginx`, so it has no endpoints. Correct the selector before forwarding it.
- Dashboard v2.7.0 is an old release. Use it for this lab only.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f pods/k8s-dashboard.yml

terraform destroy
```

## Related labs

- [`cluster-autoscaler`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/cluster-autoscaler): Node scaling through Auto Scaling Groups
- [`aws-Karpenter`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-Karpenter): Direct node provisioning with Karpenter
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
