# Persistent Storage with EBS and EFS

Persistent storage through the AWS CSI drivers: EBS for a disk attached to one node at a time, and EFS for a file system shared across pods and nodes.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with an OIDC provider
- EBS CSI, EFS CSI and VPC CNI add-ons
- IAM role assumed by the CSI driver service accounts
- Encrypted EFS file system with one mount target

| Setting | Value |
|---|---|
| Cluster name | `public-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 2 (max 2), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `controlplane/addons.tf` | CSI driver add-ons and their IAM role |
| `controlplane/oidc.tf` | OIDC provider and trust policy |
| `dataplane/nodes/efs.tf` | EFS file system and mount target |
| `pods/ebs-app.yml` | StorageClass, claim and pod using EBS |
| `pods/efs-app.yml` | StorageClass, claim and pod using EFS |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch pod-volumes-ebs-efs
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Use an EBS volume

```bash
kubectl apply -f pods/ebs-app.yml
kubectl get pvc ebs-claim
kubectl exec ebs-app -- tail /data/out.txt
```

### 2. Get the EFS file system ID and set it as `fileSystemId` in `pods/efs-app.yml`

```bash
aws efs describe-file-systems --region us-east-1 \
  --creation-token efs-storage \
  --query 'FileSystems[0].FileSystemId' --output text
```

### 3. Use the EFS file system

```bash
kubectl apply -f pods/efs-app.yml
kubectl get pvc efs-claim
kubectl exec efs-app -- tail /data/out.txt
```

## Good to know

- The EFS mount target covers only the first subnet, so pods in the other Availability Zone may fail to mount it. Add a mount target per subnet in `dataplane/nodes/efs.tf`.
- `pods/file.yml` has lost its indentation and isn't a valid manifest.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f pods/ebs-app.yml -f pods/efs-app.yml

terraform destroy
```

## Related labs

- [`pod-volumes-nfs`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-volumes-nfs): Volume types and a self-hosted NFS server
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
