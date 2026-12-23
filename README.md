# Tips

## Switching Between Projects

Each project uses its own gcloud configuration (and credentials). To switch:

```bash
gcloud config configurations activate project-0
gcloud config configurations activate project-1
gcloud config configurations activate project-2
gcloud config configurations activate project-4
```

## Rescue

Remove a VM from Terraform state while keeping its boot disk:

```bash
terraform state rm 'module.nodes["proteus-nixos-0"].google_compute_instance.node'
gcloud compute instances set-disk-auto-delete proteus-nixos-0 \
  --zone=us-west1-b \
  --device-name=proteus-nixos-0 \
  --no-auto-delete
```

## Provisioning a New Project

### 1. Create and activate a gcloud configuration

```bash
gcloud config configurations create project-<NUM>
gcloud auth login
gcloud projects list
gcloud config set project <PROJECT_ID>
```

### 2. Enable Compute Engine

This also creates the default Compute Engine service account.

```bash
gcloud services enable compute.googleapis.com
```

### 3. Find the service account email

```bash
gcloud iam service-accounts list --filter='email~compute@developer'
```

### 4. Create the Terraform credential file

Use the same approach as the existing projects:

```bash
gcloud auth application-default login
cp ~/.config/gcloud/application_default_credentials.json \
  ~/.config/gcloud/project-<NUM>.secret.json
```

### 5. Fill in `terraform.tfvars`

Create `projects/project-<NUM>/terraform.tfvars` using the values from the steps above:

```hcl
project_id = "<PROJECT_ID>"
sa_email   = "<SA_EMAIL>"
credential = "~/.config/gcloud/project-<NUM>.secret.json"
```

### 6. Apply

```bash
cd projects/project-<NUM>
terraform init
terraform plan
terraform apply
```

## DNS Records

Every project creates `<node>.proteus11451.online` A records in Cloudflare (`modules/cloudflare/node-records`).
Terraform only creates them, seeded with the node's current public IP. After that, ddclient on each host updates the IP
(`lifecycle { ignore_changes = [content] }`).

Export an API token with only `Zone -> DNS -> Edit` on the zone (the "Edit zone DNS" template) before `plan`/`apply`:

```bash
export CLOUDFLARE_API_TOKEN=$(systemd-ask-password)
```
