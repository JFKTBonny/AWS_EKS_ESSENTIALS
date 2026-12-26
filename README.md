# Pod Access Through the Node Role

What happens when pods have no AWS identity of their own: they can fall back to the node's IAM role, so every pod on the node gets the same permissions. This is the problem that [IRSA](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/IAM-Roles-for-Service-Account-IRSA) and [Pod Identity](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-Identity) solve.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- The same baseline cluster as `main`
- Node IAM role with `AmazonS3FullAccess` and `SecretsManagerReadWrite`, broad on purpose
- Node group with an IMDS hop limit of 2, so pods can reach the node's credentials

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
| `dataplane/nodes/iam.tf` | The over-permissive node role |
| `dataplane/nodes/launch-tp.tf` | Launch template with an IMDS hop limit of 2, which lets pods reach the node's credentials |
| `pods/smapp.yml` | Sample app that reads a secret |
| `notes.txt` | Risks and mitigations |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch Pod-Service-Account-RBAC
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

### 2. Run the app without a service account role and check whether it can read the secret

```bash
kubectl apply -f pods/smapp.yml
kubectl logs smapp
kubectl port-forward pod/smapp 8080:8080
```

## Good to know

- **This lab is insecure on purpose.** Use a test account, and destroy it when you finish.
- To see the protection, set `http_put_response_hop_limit` to `1` and `http_tokens` to `required` in `dataplane/nodes/launch-tp.tf`, re-apply, and recreate the pod. It should lose access.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws secretsmanager delete-secret --region us-east-1 --secret-id app-secret-1

terraform destroy
```

## Related labs

- [`IAM-Roles-for-Service-Account-IRSA`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/IAM-Roles-for-Service-Account-IRSA): IAM roles for service accounts through OIDC
- [`pod-Identity`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-Identity): IAM roles for pods with EKS Pod Identity
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
