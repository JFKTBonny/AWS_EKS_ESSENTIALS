# AWS EKS Essentials

Hands-on Amazon EKS labs built with Terraform. `main` holds the baseline cluster, and every other branch is a standalone lab on one topic, with its own README.

## Labs

### Cluster access and authentication

| Branch | Scope |
|---|---|
| [`endpoint-private-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-private-access-cluster) | Private API endpoint, reached through a bastion host |
| [`endpoint-hybrid-access-cluster`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/endpoint-hybrid-access-cluster) | Private and public endpoints, with public access limited by IP |
| [`aws-auth-cm-authentication`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-auth-cm-authentication) | User access with the older `aws-auth` ConfigMap |
| [`access-entries-and-policy-association`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/access-entries-and-policy-association) | User access with EKS access entries and policies |

### Kubernetes fundamentals

| Branch | Scope |
|---|---|
| [`kubernetes`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/kubernetes) | Kubernetes architecture and components |
| [`pod-object`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-object) | Pods, namespaces, labels, QoS, taints and tolerations |
| [`running-apps-k8s`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/running-apps-k8s) | Running images from Amazon ECR |
| [`eks-IP-address-management`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/eks-IP-address-management) | Pod density, network interfaces and IP limits |

### Storage

| Branch | Scope |
|---|---|
| [`pod-volumes-nfs`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-volumes-nfs) | Volume types and a self-hosted NFS server |
| [`pod-volumes-ebs-efs`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-volumes-ebs-efs) | Persistent storage with the EBS and EFS CSI drivers |

### Pod access to AWS services

| Branch | Scope |
|---|---|
| [`Pod-Service-Account-RBAC`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Service-Account-RBAC) | Pods inheriting the node's IAM role, and the risks |
| [`IAM-Roles-for-Service-Account-IRSA`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/IAM-Roles-for-Service-Account-IRSA) | IAM roles for service accounts through OIDC |
| [`pod-Identity`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/pod-Identity) | IAM roles for pods with EKS Pod Identity |

### Networking and service mesh

| Branch | Scope |
|---|---|
| [`Load-Balancer`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Load-Balancer) | Classic, Network and Application Load Balancers |
| [`Istio-Service-Mesh`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Istio-Service-Mesh) | Istio ingress and blue/green traffic splitting |
| [`Service-Mesh-vpc-Lattice`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Service-Mesh-vpc-Lattice) | VPC Lattice with the Kubernetes Gateway API |

### Scaling and monitoring

| Branch | Scope |
|---|---|
| [`cluster-autoscaler`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/cluster-autoscaler) | Node scaling through Auto Scaling Groups |
| [`aws-Karpenter`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/aws-Karpenter) | Direct node provisioning with Karpenter |
| [`Pod-Monitoring`](https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS/tree/Pod-Monitoring) | Kubernetes Dashboard, K9s, Lens and kubefwd |

## Baseline cluster (`main`)

- **VPC** `10.0.0.0/16` with two public and two private subnets across two Availability Zones
- **Internet gateway** and a single **NAT gateway**
- **EKS cluster** `public-endpoint-cluster` with a public API endpoint
- **Managed node group** in the private subnets

```text
.
├── main.tf            # Provider and modules
├── control-plane/     # EKS cluster and its IAM role
├── data-plane/
│   ├── network/       # VPC, subnets, gateways, security group rules
│   └── nodes/         # Node group and its IAM role
├── pods/              # Sample pod
├── notes.txt          # Notes on public endpoint security
└── script.sh          # Connects kubectl to the cluster
```

| Setting | Default | Location |
|---|---|---|
| Region and AWS profile | `us-east-1`, `default` | `main.tf` |
| Cluster name | `public-endpoint-cluster` | `control-plane/variables.tf` |
| Kubernetes version | `1.36` | `control-plane/variables.tf` |
| Instance type | `t3.small` | `data-plane/nodes/variables.tf` |
| Nodes | 2 (max 3) | `data-plane/nodes/workers.tf` |

## Prerequisites

- An AWS account with permission to create VPC, IAM, EC2 and EKS resources
- [Terraform](https://developer.hashicorp.com/terraform/install)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) with a `default` profile
- [kubectl](https://kubernetes.io/docs/tasks/tools/), within one minor version of the cluster

Some labs need extra tools, which their READMEs list.

## Quick start

```bash
git clone https://github.com/JFKTBonny/AWS_EKS_ESSENTIALS.git
cd AWS_EKS_ESSENTIALS

terraform init
terraform apply

aws eks update-kubeconfig --region us-east-1 --name public-endpoint-cluster
kubectl get nodes

kubectl apply -f pods/blueapp.yaml
kubectl wait --for=condition=Ready pod/blueapp-pod --timeout=120s
kubectl port-forward pod/blueapp-pod 8080:8080
```

Then open <http://localhost:8080>.

## Switching between labs

**Destroy the current lab before you switch branches.** Many labs reuse the same resource names, and the Terraform state stays in the folder when you switch.

```bash
terraform destroy
git switch <branch-name>
```

Then follow that branch's README. Treat the `script.sh` and `notes.txt` files as reference material unless the README tells you to run them.

## Clean up

These labs create billable resources, including the EKS control plane, EC2 instances and a NAT gateway.

1. Delete Kubernetes resources that created AWS resources, such as load balancers, volumes and Karpenter nodes.
2. Delete anything you created with the AWS CLI.
3. Run `terraform destroy`.

## Security

These labs are for learning, not production. Before adapting them:

- Restrict the public API endpoint with `public_access_cidrs`, or make it private.
- Limit SSH and NFS access to known IP ranges.
- Replace broad policies such as `AmazonS3FullAccess` with least-privilege ones.
- Never commit AWS credentials, private keys or Terraform state.
