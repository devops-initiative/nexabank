# Deployment and Recovery

## Required GitHub configuration

1. Bootstrap all state buckets with `scripts/bootstrap-state.sh dev|test|prod`.
2. Deploy `infra/environments/prod/oidc` once with approved AWS credentials. Set `github_repository` to `OWNER/REPOSITORY`.
3. Create GitHub Environment `dev`, `test`, and `prod`. Add `AWS_GITHUB_OIDC_ROLE_ARN` as an environment secret containing the role ARN output.
4. Configure required reviewers and branch protection on `main`. The `prod` environment must require reviewer approval.
5. Ensure the repository trust restricts OIDC to `repo:OWNER/REPOSITORY:ref:refs/heads/main`.

The workflow uses OIDC and never stores AWS access keys. `terraform-cd.yml` plans and applies separate EKS and ECR plans. `terraform apply` uses only the artifact produced in the plan job.

## Deployment

For `dev` and `test`, run the Terraform CD workflow through workflow dispatch or merge to `main`. Production requires selecting `prod` and receiving the configured environment approval.

The pipeline:
- initializes the encrypted S3 backend,
- creates a plan,
- requires environment approval,
- applies that exact plan,
- updates kubeconfig,
- verifies cluster status, node groups, nodes, and kube-system pods.

## Concurrent deployments

GitHub concurrency is keyed by environment. S3 state uses `use_lockfile = true`, preventing concurrent state operations.

## Rollback

Do not rerun a destroyed resource blindly. Terraform rollback is done by restoring or reviewing a prior approved change:

1. Stop further applies and preserve failed plans/log artifacts.
2. Run `terraform plan` against the desired known-good revision.
3. Review resource replacements and destructive actions.
4. Obtain production approval and apply the reviewed plan.
5. For Kubernetes workload issues, use Helm/Kubernetes revision rollback if workloads are separately managed.

The pipeline never performs automatic destructive rollback.

## State recovery

S3 bucket versioning preserves previous state objects.

1. Inventory versions: `aws s3api list-object-versions --bucket BUCKET --prefix dev/eks/terraform.tfstate`.
2. Download a reviewed known-good version.
3. Upload it to the state key only after a senior reviewer approves recovery.
4. Run `terraform init -reforce-copy`, `terraform plan`, and verify before apply.
5. If a state lock file is stale, identify and stop the original deployment process before removing the lock. Never delete a lock while Terraform is active.

## Partial apply recovery

Preserve the apply log and plan artifact. Re-run the same workflow after the infrastructure issue is resolved; Terraform reconciles only resources not yet reached or still drifted. Investigate any partial resource manually before approving a different destructive plan.
