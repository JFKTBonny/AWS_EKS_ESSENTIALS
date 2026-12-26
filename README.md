# EKS Pod Identity

A simpler alternative to IRSA. An agent on each node supplies credentials, and an EKS association links a service account to an IAM role, so no OIDC provider or service account annotation is needed.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster with the `eks-pod-identity-agent` add-on
- IAM role `pod-identity-role`, trusted by `pods.eks.amazonaws.com`
- Association between that role and `default/pod-service-account`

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
| `controlplane/addons.tf` | Pod Identity agent add-on |
| `controlplane/pod-identity.tf` | IAM role and association |
| `pods/pod-id-smapp.yml` | Service account and sample app |
| `notes.txt` | Concepts and workflow |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch pod-Identity
terraform init
terraform apply
```

Connect to the cluster:

```bash
aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes
```

## Try it

### 1. Create the secret the app reads

```bash
aws secretsmanager create-secret \
  --region us-east-1 \
  --name app-secret-1 \
  --secret-string '{"SECRET":"SuperSecret"}'
```

### 2. Check the agent and the association

```bash
kubectl get daemonset eks-pod-identity-agent -n kube-system
aws eks list-pod-identity-associations --region us-east-1 --cluster-name public-endpoint-cluster
```

### 3. Run the app

```bash
kubectl apply -f pods/pod-id-smapp.yml
kubectl logs smapp
kubectl port-forward pod/smapp 8080:8080
```

## Good to know

- The role has full S3 and Secrets Manager access. Scope it down for real use.
- Associations apply only to new pods. Recreate a pod if you change its association.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws secretsmanager delete-secret --region us-east-1 --secret-id app-secret-1

terraform destroy
```

## Related labs

- [`Pod-Service-Account-RBAC`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Service-Account-RBAC): Pods inheriting the node's IAM role, and the risks
- [`IAM-Roles-for-Service-Account-IRSA`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/IAM-Roles-for-Service-Account-IRSA): IAM roles for service accounts through OIDC
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
