# Open WebUI on AWS, with Terraform

One command creates a VM that runs [Open WebUI](https://github.com/open-webui/open-webui) with Ollama: a private chat interface for open models. It runs on CPU, so small models work best.

```
 terraform apply ──► VPC, security group, Elastic IP, Ubuntu VM
                                                   │
                              first boot: Docker ──► Open WebUI + Ollama
                                                          │
 Terraform waits for an HTTP 200 ◄────────────────────────┘
```

The default VM is a `t3.xlarge` with a 64 GB encrypted disk.

## Run it

You need Terraform 1.6 or later and an SSH key. Sign in with the AWS CLI.

```hcl
# terraform.tfvars (ignored by Git)
allowed_cidr = "203.0.113.10/32"   # your public address
admin_email  = "you@example.com"
```

```bash
terraform init
terraform apply
terraform output -raw admin_password
```

Open the `url` output, sign in with your email and that password, then download a model from the admin settings. Remove everything with `terraform destroy`, because the VM costs money while it exists.

## Limits

- The configuration passes `terraform validate` and tests with a simulated provider. This version has not been deployed to a real account yet.
- The interface uses HTTP, without encryption. Only `allowed_cidr` can reach it. Add HTTPS before wider use.
- The admin password is stored in the Terraform state and in the VM's start-up data. Keep the state private and change the password after the first login.

The same project for Azure, with an optional GPU: [llm-terra-azure](https://github.com/zakaria-statistics/llm-terra-azure).
