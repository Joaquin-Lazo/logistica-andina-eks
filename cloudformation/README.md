# CloudFormation — infrastructure automation (adapted from course template)

This is the same VPC + ECR + EKS pattern your teacher's `tienda-perritos`
template used, adapted to Logística Andina: 3 ECR repos matching your
actual services, cluster/node names updated, and a couple of parameters
added so you don't have to hand-edit the file each time.

**What changed vs. the original template:**
- ECR repos renamed: `tienda-frontend/backend/db` → `logistica-frontend`,
  `logistica-ventas`, `logistica-despachos` (one per real service), each
  with vulnerability scanning on push and a lifecycle rule that keeps
  only the last 10 images so nothing piles up during testing.
- Cluster/node names updated (`devopseks` → `logistica-eks`), and the
  hardcoded `kubernetes.io/cluster/devopseks` tag is now driven by a
  `ClusterName` parameter so the tag can never drift out of sync with
  the actual cluster name again.
- `EksClusterRoleName` / `EksNodeRoleName` now default to `LabRole` —
  in Learner Lab you almost always pass the same role for both.
- Fixed `Version: "1.35"` (not a real EKS version) → parameterized as
  `ClusterVersion`, defaulting to `"1.31"`. **Check currently supported
  versions before deploying** — EKS retires old ones on a schedule, so
  confirm with `aws eks describe-addon-versions` or the console rather
  than trusting any hardcoded default, including this one.
- Node group instance type/sizing exposed as parameters
  (`NodeInstanceType`, `NodeDesiredSize`, `NodeMinSize`, `NodeMaxSize`),
  defaulting to `t3.medium` / 2 desired — right-sized for a class
  project instead of the original `t3.large`.
- Added ECR repo URIs and the `update-kubeconfig` command to Outputs,
  so both are one CLI call away instead of console-hunting.

**Kept identical to the original:** the whole VPC/subnet/NAT topology
(2 public + 4 private subnets across 2 AZs, NAT Gateway, all 5 EKS
addons). This is a private-subnet node group behind NAT, which costs
more and takes a bit longer to provision than a public-subnet-only
design — but it's the exact pattern your course already validated, so
sticking with it is the safer defensible choice for the exam.

## Monday-morning flow

```bash
cd cloudformation
chmod +x deploy.sh destroy.sh

./deploy.sh
```

Expect roughly the same **12-20 minutes** as before — the EKS control
plane wait dominates regardless of which tool provisions it.

Once the stack finishes, grab the ECR URIs from the output table and
confirm they match what your `deploy-eks.yml` workflow expects
(`logistica-frontend`, `logistica-ventas`, `logistica-despachos` — no
changes needed there, the names already match). Trigger the workflow
as before.

## The moment you have your screenshots

```bash
./destroy.sh
```

This empties each ECR repo first (CloudFormation refuses to delete a
repo that still has images — unlike the Terraform version, there's no
`force_delete` equivalent here) and then deletes the whole stack.
**Do this immediately after screenshotting** — this is what actually
protects your Learner Lab budget, same as before.

## If the stack gets stuck mid-delete

EKS occasionally leaves an orphaned ENI that blocks subnet/VPC
deletion. If `delete-stack` hangs on the VPC:
1. Check the Events tab in the CloudFormation console for the specific
   resource stuck in `DELETE_FAILED`.
2. Usually it's a leftover ENI from the EKS cluster's networking — find
   it under EC2 → Network Interfaces (filtered by the VPC ID) and
   delete it manually, then retry `delete-stack`.
