# Open WebUI on an AWS VM, with Terraform

Terraform for one Debian VM (`t3.xlarge`, CPU only) that installs Docker and runs Open WebUI with Ollama.

```
 Terraform ──► VPC, security group, Elastic IP, EC2 ──► start script ──► Open WebUI
                                                                           │
 Terraform waits for an HTTP 200 ◄─────────────────────────────────────────┘
```

## Status: experiment

- The SSH key path in `vm.tf` points to one Windows computer. Change it before use.
- `scripts/provision_basic.sh` creates an admin with a fixed example password. Change it before use.
- SSH and HTTP are open to any address, and there is no HTTPS.
- The Elastic IP is protected from deletion, so `terraform destroy` stops there until you remove `prevent_destroy`.
