# aks-playground

Creates an AKS cluster in a KodeKloud Azure playground, the way a team would: pull request, tag, plan, approval, apply.

- `terraform/`: the cluster
- `.github/workflows/`: 1 check, 2 release, 3 destroy
- `scripts/new-session.sh`: run once per playground session

No secrets are stored in this repo. They live in GitHub Actions secrets.
