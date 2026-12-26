# Kubernetes Volumes and NFS

Kubernetes volume types, from temporary storage to persistent storage on a self-hosted NFS server.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with a public endpoint
- Ubuntu EC2 instance running an NFS server that exports `/mnt/nfs_share` to the VPC
- SSH key pair saved as `key.pem`

| Setting | Value |
|---|---|
| Cluster name | `public-endpoint-cluster` |
| Kubernetes version | `1.36` |
| Region | `us-east-1` |
| AWS profile | `default` |
| Nodes | 1 (max 3), `t3.small` |

## Key files

| Path | Purpose |
|---|---|
| `nfs/` | NFS server, key pair and security group |
| `pods/ephemeral.yml` | `emptyDir` volume |
| `pods/hostpath.yml` | `hostPath` volume |
| `pods/secret.yml` | Secret mounted as files |
| `pods/persistent-provisioner.yml` | Dynamic provisioning with the NFS CSI driver |
| `pods/persistent-gp2.yml` | Static NFS PersistentVolume and claim |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch pod-volumes-nfs
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Try temporary and node-local storage

```bash
kubectl apply -f pods/ephemeral.yml
kubectl exec blueapp -- tail /data/out.txt
kubectl apply -f pods/hostpath.yml
```

### 2. Install the NFS CSI driver

```bash
curl -skSL https://raw.githubusercontent.com/kubernetes-csi/csi-driver-nfs/v4.5.0/deploy/install-driver.sh | bash -s v4.5.0 --
kubectl -n kube-system get pods -l app=csi-nfs-controller
```

### 3. Get the NFS server's private IP and set it as `server` in `pods/persistent-provisioner.yml`

```bash
aws ec2 describe-instances --region us-east-1 \
  --filters Name=tag:Name,Values=nfs-instance Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[].PrivateIpAddress' --output text
```

### 4. Create the claim and pod

```bash
kubectl apply -f pods/persistent-provisioner.yml
kubectl get pvc nfs-pvc
kubectl exec blueapp-nfs-pov -- tail /data/out.txt
```

## Good to know

- In `persistent-gp2.yml`, the claim selects the label `environment: dev`, but the volume doesn't have it, so the claim stays pending. Add that label to the volume first.
- `persistent-gp2.yml` and `persistent-provisioner.yml` both create a claim named `nfs-pvc`, and `ephemeral.yml` and `secret.yml` both create a pod named `blueapp`. Use one of each pair at a time.
- The NFS server exposes ports 22, 111 and 2049 to `0.0.0.0/0`. Restrict them in `nfs/variables.tf`.
- `script.sh` is a collection of notes. Don't run it as a script.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
kubectl delete -f pods/persistent-provisioner.yml

terraform destroy
```

## Related labs

- [`pod-volumes-ebs-efs`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-volumes-ebs-efs): Persistent storage with the EBS and EFS CSI drivers
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
