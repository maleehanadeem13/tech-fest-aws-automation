# Tech Fest Website: Automated Deployment on AWS

Terraform creates the network, two Ubuntu servers and a load balancer. Ansible installs Nginx and the website.

## Design decisions
| Area | Choice | Why |
|---|---|---|
| Network | VPC 10.0.0.0/16; public subnets 10.0.1.0/24 and 10.0.2.0/24 in two AZs | Room to grow; one AZ can fail; the load balancer needs two AZs |
| Web server | Nginx; page sent with the Ansible template module | Light and simple; template fills in each hostname |
| Load balancer | AWS Application Load Balancer | Managed, health checks, one DNS address |
| Secrets | SSH key kept on the laptop; only the public key goes to AWS; tfvars, state and keys are gitignored | Nothing secret is pushed |
| State | Private, encrypted S3 bucket | State is not stored in Git |
| Cost | t3.micro, 2 servers, tags, `terraform destroy` after use | The ALB is billed while it exists |
| Extra feature | GitHub Actions runs `terraform validate` | Errors are caught on every push |

## Run
1. Create the S3 bucket and set its name in `terraform/backend.tf`.
2. `ssh-keygen -t ed25519 -f ~/.ssh/techfest-key`
3. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your IP.
4. In `terraform/`: `terraform init && terraform apply`
5. `terraform output -raw ansible_inventory > ../ansible/inventory.ini`
6. In `ansible/`: `ansible all -i inventory.ini -m ping`, then `ansible-playbook -i inventory.ini playbook.yml`
7. Open the `website_url` output. When finished: `terraform destroy`
