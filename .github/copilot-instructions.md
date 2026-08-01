# Colima Terraform Instructions

## Commands

Run commands from the repository root:

```sh
# Initialize providers (needed before validation or planning on a fresh clone)
terraform init

# Format check
terraform fmt -check -recursive

# Validate the complete root module
terraform validate

# Preview or apply the local-cluster deployment
terraform plan
terraform apply
```

There is no automated test suite or single-test command. `terraform validate` validates the complete configuration; `terraform plan` also requires access to the configured Kubernetes cluster and the Helm chart repositories.

## Architecture

This root Terraform module provisions a Colima-hosted Kubernetes platform. The Kubernetes provider reads `~/.kube/config`; the Helm provider explicitly targets its `colima` context. Start the cluster with Kubernetes enabled before planning or applying:

```sh
colima start --kubernetes --cpu 4 --memory 8
```

`ns.tf` creates the `argo-cd`, `istio-ingress`, `istio-system`, and `monitoring` namespaces. Their Istio and Pod Security labels are part of the platform configuration and determine the security/injection behavior required by the releases.

The Helm releases are split by platform capability:

- `bootstrap-argo-cd.tf` installs Argo CD in `argo-cd`.
- `addon-istio.tf` installs Istio ambient mode. The base chart must exist before CNI, Istiod, ztunnel, and the ingress gateway; the gateway also waits for Istiod.
- `addon-kube-prometheus-stack.tf` installs Prometheus in `monitoring`.
- `addon-kiali.tf` installs Kiali in `istio-system` and points it at the kube-prometheus-stack Prometheus service.

Chart repositories and versions are input variables, with repository-specific values in the committed `terraform.tfvars`. Helm customizations live in `helm-values/*.yaml`; Argo CD's metrics ServiceMonitors are intentionally configured with the Argo CD `SkipDryRunOnMissingResource` sync option.

The README documents optional post-provisioning usage: installing Kubernetes Gateway CRDs, deploying Istio Bookinfo and observability add-ons, strict mTLS in `default`, and accessing the ingress through its service DNS name or a port-forward.

## Repository conventions

- Keep chart repository URLs and versions variable-driven: add a variable in `variables.tf` and set its value in `terraform.tfvars` rather than hardcoding a version in a release.
- Helm values files are loaded as `yamlencode(yamldecode(file(...)))`. Preserve this pattern when adding or modifying a release's values file.
- Reference namespace resource attributes for release namespaces, rather than duplicating namespace strings, so Terraform retains the implicit dependency.
- Add explicit `depends_on` only for Helm chart ordering that namespace references cannot model, as done for Istio's base, control-plane, and gateway releases.
- Preserve the deliberate namespace labels and Kiali Prometheus URL when changing platform components; they encode ambient-mesh, injection, Pod Security, and cross-namespace service integration requirements.
- Use two-space indentation, LF endings, final newlines, and no trailing whitespace, per `.editorconfig`.
