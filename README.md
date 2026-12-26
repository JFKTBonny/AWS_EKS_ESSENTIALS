# IAM Roles for Service Accounts (IRSA)

Giving a pod its own IAM role through its Kubernetes service account. EKS issues the pod a signed token, and AWS STS exchanges it for temporary credentials using the cluster's OIDC provider.

> Part of [AWS EKS Essentials](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS), a set of hands-on EKS labs. Each branch is a standalone lab.

## What Terraform creates

A VPC with public and private subnets and a NAT gateway, plus:

- EKS cluster and an IAM OIDC provider for it
- IAM role `IRSARole`, which only the listed service accounts can assume
- Node group with a custom launch template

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
| `controlplane/oidc.tf` | OIDC provider, trust policy and `IRSARole` |
| `pods/smapp.yml` | Annotated service account and sample app |
| `notes.txt` | Step-by-step IRSA flow |

## Before you start

- Install Terraform, the AWS CLI v2 and kubectl. See the [main README](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#prerequisites).

## Deploy

```bash
git switch IAM-Roles-for-Service-Account-IRSA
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

### 2. Run the app with your account ID filled in

```bash
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
sed "s/ACCOUNTID/$ACCOUNT_ID/" pods/smapp.yml | kubectl apply -f -
kubectl logs smapp
```

### 3. Confirm that EKS injected the role and token settings

```bash
kubectl get pod smapp -o yaml | grep -A1 -E 'AWS_ROLE_ARN|AWS_WEB_IDENTITY_TOKEN_FILE'
```

## Good to know

- The node role has no Secrets Manager access, so the app's access can only come from `IRSARole`.
- `IRSARole` has full S3 and Secrets Manager access. Scope it down for real use.
- `crds.yaml` and `iam_policy.json` aren't used by the steps in this lab.

## Clean up

These resources cost money while they run. Remove them when you finish:

```bash
aws secretsmanager delete-secret --region us-east-1 --secret-id app-secret-1

terraform destroy
```

## Related labs

- [`Pod-Service-Account-RBAC`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Service-Account-RBAC): Pods inheriting the node's IAM role, and the risks
- [`pod-Identity`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-Identity): IAM roles for pods with EKS Pod Identity
- [All labs](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS#labs)
