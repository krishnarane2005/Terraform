# 📘 Terraform Learning Notes

> **Date:** January 15-16, 2026
> **Provider:** AWS
> **Provider Version:** hashicorp/aws v6.28.0

---

## 📌 What is Terraform?

Terraform is an **Infrastructure as Code (IaC)** tool created by HashiCorp. It allows you to define and provision infrastructure using a declarative configuration language called **HCL (HashiCorp Configuration Language)**.

### Key Benefits:
- **Declarative** - You describe the desired state, Terraform figures out how to achieve it
- **Provider-agnostic** - Works with AWS, Azure, GCP, and many more
- **Version Control** - Infrastructure can be versioned and tracked
- **Reusable** - Configurations can be modularized and reused

---

## 📁 Important Terraform Files

| File | Description |
|------|-------------|
| `main.tf` | Terraform and AWS provider configuration |
| `variables.tf` | Configurable AWS, network, instance, and SSH settings |
| `network.tf` | VPC, subnets, routes, and security group |
| `compute.tf` | Network interface, Elastic IP, key pair, and EC2 instances |
| `outputs.tf` | Public and private instance IP outputs |
| `terraform.tfstate` | Local infrastructure state; do not commit |
| `terraform.tfstate.backup` | Local state backup; do not commit |
| `.terraform.lock.hcl` | Lock file recording provider versions |
| `.terraform/` | Directory containing downloaded providers |

---

## 🔧 My Configuration

### Provider Configuration

```hcl
provider "aws" {
  region = var.aws_region
}
```

> **Security Tip:** Do not put AWS access keys in Terraform files or commit state files. The AWS provider uses the standard AWS credential chain, such as credentials configured with the AWS CLI or supported environment variables.

### Resource Syntax

```hcl
resource "<provider>_<resource_type>" "name" {
  config options... {
    key  = "value"
    key2 = "another value"
  }
}
```

---

## 🌐 Complete AWS Infrastructure Project (Day 2)

### 📋 Project Steps Followed:
1. ✅ Create a VPC
2. ✅ Create an Internet Gateway (IGW)
3. ✅ Create a custom Route Table
4. ✅ Create a Subnet
5. ✅ Associate the Subnet with Route Table
6. ✅ Create Security Group to allow ports 22, 80, 443
7. ✅ Create a Network Interface with an IP in the subnet
8. ✅ Assign an Elastic IP to the Network Interface
9. ✅ Create Amazon Linux server and install/enable Apache web server

---

### 1️⃣ VPC (Virtual Private Cloud)

```hcl
resource "aws_vpc" "TerrVPC" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "TerrVPC"
  }
}
```

**Explanation:**
- `cidr_block` - IP address range for the VPC (10.0.0.0 to 10.0.255.255 = 65,536 IPs)
- Creates an isolated virtual network in AWS

---

### 2️⃣ Internet Gateway

```hcl
resource "aws_internet_gateway" "terrIgw" {
  vpc_id = aws_vpc.TerrVPC.id
  tags = {
    Name = "TerrIgw"
  }
}
```

**Explanation:**
- `vpc_id` - References the VPC using `aws_vpc.TerrVPC.id`
- Allows communication between VPC and the internet
- Required for public subnets

---

### 3️⃣ Route Table

```hcl
resource "aws_route_table" "terrRouteTable" {
  vpc_id = aws_vpc.TerrVPC.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.terrIgw.id
  }
  route {
    ipv6_cidr_block = "::/0"
    gateway_id = aws_internet_gateway.terrIgw.id
  }
  tags = {
    Name = "TerrRouteTable"
  }
}
```

**Explanation:**
- `0.0.0.0/0` - Route all IPv4 traffic to the internet gateway
- `::/0` - Route all IPv6 traffic to the internet gateway
- Defines how traffic is directed in/out of subnets

---

### 4️⃣ Subnet

```hcl
resource "aws_subnet" "terrSubnet" {
  vpc_id            = aws_vpc.TerrVPC.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags = {
    Name = "TerrSubnet"
  }
}
```

**Explanation:**
- `cidr_block = "10.0.1.0/24"` - Subnet range (10.0.1.0 to 10.0.1.255 = 256 IPs)
- `availability_zone` - Physical location within the region
- Subnet is a subdivision of the VPC

---

### 5️⃣ Route Table Association

```hcl
resource "aws_route_table_association" "terrRouteTableAssociation" {
  subnet_id      = aws_subnet.terrSubnet.id
  route_table_id = aws_route_table.terrRouteTable.id
}
```

**Explanation:**
- Links the subnet to the route table
- Without this, subnet uses the default/main route table

---

### 6️⃣ Security Group

```hcl
resource "aws_security_group" "terrSecurityGroup" {
  vpc_id      = aws_vpc.TerrVPC.id
  name        = "terrSecurityGroup"
  description = "Allow SSH, HTTP, and HTTPS inbound traffic"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "terrSecurityGroup"
  }
}
```

**Explanation:**
| Rule | Port | Purpose |
|------|------|---------|
| SSH | 22 | Remote terminal access |
| HTTP | 80 | Web traffic (unencrypted) |
| HTTPS | 443 | Web traffic (encrypted) |
| Egress `-1` | All | Allow all outbound traffic |

- `ingress` = Inbound rules (traffic coming IN)
- `egress` = Outbound rules (traffic going OUT)
- `protocol = "-1"` means ALL protocols

---

### 7️⃣ Network Interface

```hcl
resource "aws_network_interface" "terrNetworkInterface" {
  subnet_id       = aws_subnet.terrSubnet.id
  private_ips     = ["10.0.1.50"]
  security_groups = [aws_security_group.terrSecurityGroup.id]
  tags = {
    Name = "terrNetworkInterface"
  }
}
```

**Explanation:**
- `private_ips` - Assign a specific private IP address
- Attaches the security group to this interface
- Acts as a virtual network card for the EC2 instance

---

### 8️⃣ Elastic IP

```hcl
resource "aws_eip" "terrEip" {
  domain                    = "vpc"
  network_interface         = aws_network_interface.terrNetworkInterface.id
  associate_with_private_ip = "10.0.1.50"
  depends_on                = [aws_internet_gateway.terrIgw, aws_instance.terrAmazonLinuxInstance]
  tags = {
    Name = "terrEip"
  }
}
```

**Explanation:**
- `domain = "vpc"` - EIP is for use in a VPC (replaced deprecated `vpc = true`)
- `associate_with_private_ip` - Maps to the private IP on the network interface
- `depends_on` - Ensures IGW and Instance are created first
- Provides a static public IP that persists even if instance restarts

---

### 9️⃣ EC2 Instance with User Data

```hcl
resource "aws_instance" "terrAmazonLinuxInstance" {
  ami               = "ami-07ff62358b87c7116"
  instance_type     = "t3.micro"
  availability_zone = "us-east-1a"
  key_name          = "ec2-terraform"

  primary_network_interface {
    network_interface_id = aws_network_interface.terrNetworkInterface.id
  }

  user_data = <<-EOF
              #!/bin/bash
              sudo yum update -y
              sudo yum install -y httpd
              sudo systemctl start httpd
              sudo systemctl enable httpd
              echo "<h1>Hello from Terraform!</h1>" | sudo tee /var/www/html/index.html
              EOF

  tags = {
    Name = "terrAmazonLinuxInstance"
  }
}
```

**Explanation:**
- `key_name` - Name of SSH key pair in AWS (without `.pem` extension!)
- `primary_network_interface` - Attaches the pre-created network interface
- `user_data` - Bootstrap script that runs on first boot

**User Data Script Breakdown:**
| Command | Purpose |
|---------|---------|
| `yum update -y` | Update all packages |
| `yum install -y httpd` | Install Apache web server |
| `systemctl start httpd` | Start Apache |
| `systemctl enable httpd` | Enable Apache on boot |
| `echo ... > index.html` | Create test web page |

> 📝 **Note:** Use `yum` for Amazon Linux/RHEL, use `apt` for Ubuntu/Debian

---

## 🔗 Resource Dependencies & References

### How Resources Reference Each Other:

```
aws_vpc.TerrVPC.id
       ↓
aws_internet_gateway.terrIgw.id ←──┐
       ↓                           │
aws_route_table.terrRouteTable.id  │
       ↓                           │
aws_subnet.terrSubnet.id           │
       ↓                           │
aws_security_group.terrSecurityGroup.id
       ↓                           │
aws_network_interface.terrNetworkInterface.id
       ↓                           │
aws_instance.terrAmazonLinuxInstance ──────────┐
       ↓                                       │
aws_eip.terrEip (depends_on: IGW + Instance) ──┘
```

### Referencing Attributes:
```hcl
# Reference another resource's ID
vpc_id = aws_vpc.TerrVPC.id

# Reference another resource's attribute
subnet_id = aws_subnet.terrSubnet.id
```

---

## ⚠️ Common Errors & Fixes

### 1. `vpc = true` Deprecated Error
```
Error: Unexpected attribute "vpc"
```
**Fix:** Use `domain = "vpc"` instead of `vpc = true`

### 2. `key_name` with `.pem` Extension
```hcl
# ❌ Wrong
key_name = "ec2-terraform.pem"

# ✅ Correct
key_name = "ec2-terraform"
```
The `key_name` is the AWS key pair name, NOT the local file path!

### 3. `network_interface` Deprecated Warning
```
Warning: network_interface is deprecated
```
**Fix:** Use `primary_network_interface` instead:
```hcl
# ❌ Old (deprecated)
network_interface {
  network_interface_id = aws_network_interface.terrNetworkInterface.id
  device_index         = 0
}

# ✅ New
primary_network_interface {
  network_interface_id = aws_network_interface.terrNetworkInterface.id
}
```

### 4. EIP Association Error (Instance Pending)
```
Error: IncorrectInstanceState: The pending-instance-running instance...
```
**Fix:** Add instance to EIP's `depends_on`:
```hcl
depends_on = [aws_internet_gateway.terrIgw, aws_instance.terrAmazonLinuxInstance]
```

### 5. VPC Limit Exceeded
```
Error: VpcLimitExceeded: The maximum number of VPCs has been reached
```
**Fix:** Delete unused VPCs in AWS Console or request limit increase

---

## 💻 Terraform Commands Used

### 1️⃣ `terraform init`

**Purpose:** Initializes the Terraform working directory, downloads required providers.

```powershell
PS D:\false\Terraform_Details> terraform init
```

**Output:**
```
Initializing the backend...
Initializing provider plugins...
- Finding latest version of hashicorp/aws...
- Installing hashicorp/aws v6.28.0...
- Installed hashicorp/aws v6.28.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

**Key Points:**
- Run this command first in any new Terraform project
- Run again if you add new providers or modules
- Creates `.terraform/` directory and `.terraform.lock.hcl`

---

### 2️⃣ `terraform plan`

**Purpose:** Creates an execution plan showing what Terraform will do without making changes.

```powershell
PS D:\false\Terraform_Details> terraform plan
```

**Output Symbols:**
| Symbol | Meaning |
|--------|---------|
| `+` | Resource will be **created** |
| `-` | Resource will be **destroyed** |
| `~` | Resource will be **modified in-place** |
| `-/+` | Resource will be **destroyed and recreated** |

**My Plan Output:**
```
Terraform will perform the following actions:

  # aws_instance.webapp will be created
  + resource "aws_instance" "webapp" {
      + ami           = "ami-07ff62358b87c7116"
      + instance_type = "t3.micro"
      + tags          = {
          + "Name" = "WebAppInstance"
        }
      ...
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

**Pro Tip:** Use `terraform plan -out=plan.tfplan` to save the plan and guarantee the exact execution with `terraform apply plan.tfplan`

---

### 3️⃣ `terraform apply`

**Purpose:** Applies the changes to reach the desired state of the configuration.

```powershell
PS D:\false\Terraform_Details> terraform apply
```

**What Happens:**
1. Terraform shows the execution plan
2. Prompts for confirmation (type `yes`)
3. Creates/modifies/destroys resources
4. Updates the state file

**My Apply Output:**
```
Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

aws_instance.webapp: Creating...
aws_instance.webapp: Still creating... [00m10s elapsed]
aws_instance.webapp: Creation complete after 18s [id=i-019340fc028a9aadb]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

**Running Apply Again (Idempotent):**
```
aws_instance.webapp: Refreshing state... [id=i-019340fc028a9aadb]

No changes. Your infrastructure matches the configuration.

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

> 💡 **Idempotency:** Running `terraform apply` multiple times with the same config produces the same result!

---

### 4️⃣ `terraform destroy`

**Purpose:** Destroys all resources managed by Terraform in the current configuration.

```powershell
PS D:\false\Terraform_Details> terraform destroy
```

**What Happens:**
1. Terraform shows what will be destroyed
2. Prompts for confirmation (type `yes`)
3. Destroys all managed resources
4. Updates the state file

**My Destroy Output:**
```
# aws_instance.webapp will be destroyed
  - resource "aws_instance" "webapp" {
      - ami               = "ami-07ff62358b87c7116" -> null
      - instance_type     = "t3.micro" -> null
      - public_ip         = "54.242.136.158" -> null
      - private_ip        = "172.31.20.95" -> null
      ...
    }

Plan: 0 to add, 0 to change, 1 to destroy.

aws_instance.webapp: Destroying... [id=i-019340fc028a9aadb]
aws_instance.webapp: Still destroying... [id=i-019340fc028a9aadb, 00m10s elapsed]
```

> ⚠️ **Warning:** `terraform destroy` has no undo! Always double-check before confirming.

### 5️⃣ `terraform destroy --auto-approve`

**Purpose:** Destroys all resources WITHOUT asking for confirmation.

```powershell
PS D:\false\Terraform_Details> terraform destroy --auto-approve
```

**When to Use:**
- In scripts/automation
- When you're sure you want to destroy everything
- CI/CD pipelines

> ⚠️ **Danger:** No confirmation prompt! Use carefully.

---

## 📊 Resource Details After Creation

When my EC2 instance was created, it received these values:

| Property | Value |
|----------|-------|
| Instance ID | `i-019340fc028a9aadb` |
| AMI | `ami-07ff62358b87c7116` |
| Instance Type | `t3.micro` |
| Region | `us-east-1` |
| Availability Zone | `us-east-1a` |
| Public IP | `54.242.136.158` |
| Private IP | `172.31.20.95` |
| Public DNS | `ec2-54-242-136-158.compute-1.amazonaws.com` |
| Private DNS | `ip-172-31-20-95.ec2.internal` |
| Security Group | `default` |
| Subnet | `subnet-0f258d0841ef8fa20` |

---

## 🏗️ Complete Infrastructure Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        AWS Cloud                                 │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │                  VPC (10.0.0.0/16)                        │  │
│  │                     TerrVPC                                │  │
│  │  ┌─────────────────────────────────────────────────────┐  │  │
│  │  │            Subnet (10.0.1.0/24)                     │  │  │
│  │  │               us-east-1a                            │  │  │
│  │  │  ┌───────────────────────────────────────────────┐  │  │  │
│  │  │  │         EC2 Instance (t3.micro)               │  │  │  │
│  │  │  │         Private IP: 10.0.1.50                 │  │  │  │
│  │  │  │         Apache Web Server (httpd)             │  │  │  │
│  │  │  │                                               │  │  │  │
│  │  │  │  ┌─────────────────────────────────────────┐  │  │  │  │
│  │  │  │  │     Network Interface (ENI)             │  │  │  │  │
│  │  │  │  │     Security Group: 22, 80, 443         │  │  │  │  │
│  │  │  │  └─────────────────────────────────────────┘  │  │  │  │
│  │  │  └───────────────────────────────────────────────┘  │  │  │
│  │  └─────────────────────────────────────────────────────┘  │  │
│  │                          │                                 │  │
│  │                   Route Table                              │  │
│  │              (0.0.0.0/0 → IGW)                             │  │
│  │                          │                                 │  │
│  │               Internet Gateway                             │  │
│  │                    TerrIgw                                 │  │
│  └──────────────────────────┼────────────────────────────────┘  │
│                             │                                    │
│                      Elastic IP                                  │
│                   (Public IP Address)                            │
└─────────────────────────────┼────────────────────────────────────┘
                              │
                         🌐 Internet
```

---

## 📝 Terraform Workflow Summary

```
┌─────────────────┐
│  Write Config   │  (main.tf)
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ terraform init  │  Initialize & download providers
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ terraform plan  │  Preview changes
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ terraform apply │  Apply changes
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│terraform destroy│  Clean up (when done)
└─────────────────┘
```

---

## � All Terraform Commands Reference

### 🚀 Core Workflow Commands

| Command | Description |
|---------|-------------|
| `terraform init` | Initialize working directory, download providers and modules |
| `terraform plan` | Preview changes without applying them |
| `terraform apply` | Apply changes to create/update infrastructure |
| `terraform destroy` | Destroy all managed infrastructure |

### ⚡ Command Flags & Variations

| Command | Description |
|---------|-------------|
| `terraform apply -auto-approve` | Apply without confirmation prompt |
| `terraform destroy -auto-approve` | Destroy without confirmation prompt |
| `terraform plan -out=plan.tfplan` | Save plan to file for exact execution |
| `terraform apply plan.tfplan` | Apply a saved plan file |
| `terraform apply -target=aws_instance.example` | Apply only specific resource |
| `terraform destroy -target=aws_instance.example` | Destroy only specific resource |
| `terraform plan -var="instance_type=t3.small"` | Pass variable via command line |
| `terraform apply -var-file="prod.tfvars"` | Use specific variable file |

### 📋 State Management Commands

| Command | Description |
|---------|-------------|
| `terraform show` | Show current state in human-readable format |
| `terraform state list` | List all resources in state file |
| `terraform state show aws_instance.example` | Show details of specific resource in state |
| `terraform state mv` | Move resource in state (rename) |
| `terraform state rm aws_instance.example` | Remove resource from state (doesn't destroy) |
| `terraform state pull` | Download and output remote state |
| `terraform state push` | Upload local state to remote |
| `terraform refresh` | Update state file with real infrastructure |

### ✅ Validation & Formatting Commands

| Command | Description |
|---------|-------------|
| `terraform fmt` | Format `.tf` files to canonical style |
| `terraform fmt -check` | Check if files are formatted (CI/CD) |
| `terraform fmt -recursive` | Format all files in subdirectories |
| `terraform validate` | Validate configuration syntax and logic |

### 📤 Output Commands

| Command | Description |
|---------|-------------|
| `terraform output` | Display all outputs |
| `terraform output instance_ip` | Display specific output value |
| `terraform output -json` | Display outputs in JSON format |
| `terraform output -raw instance_ip` | Display raw value (no quotes) |

### 🔧 Workspace Commands

| Command | Description |
|---------|-------------|
| `terraform workspace list` | List all workspaces |
| `terraform workspace new dev` | Create new workspace named "dev" |
| `terraform workspace select prod` | Switch to workspace "prod" |
| `terraform workspace show` | Show current workspace name |
| `terraform workspace delete dev` | Delete workspace "dev" |

### 📦 Import & Graph Commands

| Command | Description |
|---------|-------------|
| `terraform import aws_instance.example i-1234567890` | Import existing resource into state |
| `terraform graph` | Generate dependency graph (DOT format) |
| `terraform graph \| dot -Tpng > graph.png` | Create visual graph image |

### 🔐 Provider Commands

| Command | Description |
|---------|-------------|
| `terraform providers` | Show providers required by configuration |
| `terraform providers lock` | Write provider dependency locks |
| `terraform version` | Show Terraform and provider versions |

### 🧹 Cleanup Commands

| Command | Description |
|---------|-------------|
| `terraform force-unlock LOCK_ID` | Manually unlock state if stuck |
| `rm -rf .terraform` | Remove downloaded providers (then run init) |
| `rm terraform.tfstate*` | Remove local state files (dangerous!) |

### 📊 Debug & Logging

| Command | Description |
|---------|-------------|
| `$env:TF_LOG="DEBUG"` | Enable debug logging (PowerShell) |
| `$env:TF_LOG="TRACE"` | Enable trace logging (most verbose) |
| `$env:TF_LOG=""` | Disable logging |
| `terraform console` | Interactive console for expressions |

---

## 📚 Key Concepts to Remember

1. **State File** - Terraform tracks what it manages in `terraform.tfstate`
2. **Providers** - Plugins that interact with cloud providers (AWS, Azure, etc.)
3. **Resources** - Infrastructure components (instances, networks, etc.)
4. **Declarative** - You define the end state, not the steps to get there
5. **Idempotent** - Running the same config multiple times = same result

---

## 📤 Terraform Outputs

Outputs allow you to extract and display information about your infrastructure after `terraform apply`.

### My Output Configuration

```hcl
output "ec2-instance" {
  value = [aws_instance.terrAmazonLinuxInstance, aws_eip.terrEip, aws_network_interface.terrNetworkInterface]
}
```

**Explanation:**
- `output` - Block type for defining outputs
- `"ec2-instance"` - Name of the output
- `value` - What to display (can be a single resource or a list)

### Output Syntax

```hcl
output "name" {
  value       = <resource>.<name>.<attribute>
  description = "Optional description"
  sensitive   = false  # Set to true to hide in logs
}
```

### Common Output Examples

```hcl
# Single attribute
output "instance_public_ip" {
  value = aws_eip.terrEip.public_ip
}

# Multiple attributes
output "instance_details" {
  value = {
    public_ip  = aws_eip.terrEip.public_ip
    private_ip = aws_instance.terrAmazonLinuxInstance.private_ip
    id         = aws_instance.terrAmazonLinuxInstance.id
  }
}

# List of resources
output "all_resources" {
  value = [aws_instance.terrAmazonLinuxInstance, aws_eip.terrEip]
}
```

### Viewing Outputs

```powershell
# After apply, outputs are shown automatically
terraform apply

# View outputs anytime
terraform output

# View specific output
terraform output ec2-instance

# View in JSON format
terraform output -json
```

### Why Use Outputs?

| Use Case | Example |
|----------|---------|
| Display public IP | Access your server after creation |
| Pass data between modules | Share VPC ID with other modules |
| Integration with scripts | Use output values in CI/CD |
| Documentation | Show important resource info |

---

## 🎯 Next Steps to Learn

- [ ] Variables and `variables.tf`
- [x] Outputs and `outputs.tf` ✅
- [ ] Data sources
- [ ] Modules
- [ ] Remote state (S3 backend)
- [ ] Workspaces
- [ ] Provisioners
- [x] VPC and Networking ✅
- [x] Security Groups ✅
- [x] Elastic IPs ✅
- [x] User Data (Bootstrap Scripts) ✅
- [x] Resource Dependencies ✅

---

## 📖 AWS Resources Learned

| Resource Type | Purpose |
|---------------|---------|
| `aws_vpc` | Virtual Private Cloud - Isolated network |
| `aws_internet_gateway` | Connect VPC to internet |
| `aws_route_table` | Define traffic routing rules |
| `aws_subnet` | Subdivision of VPC |
| `aws_route_table_association` | Link subnet to route table |
| `aws_security_group` | Firewall rules (ingress/egress) |
| `aws_network_interface` | Virtual network card |
| `aws_eip` | Static public IP address |
| `aws_instance` | EC2 virtual machine |

---
