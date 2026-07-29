# Highly Available Docker Web Application on AWS

A production-style AWS portfolio project demonstrating high availability, containerisation, infrastructure automation, monitoring, security and automated validation.

## Project overview

This project demonstrates how to design, deploy, monitor and test a highly available Dockerised web application on AWS.

The infrastructure was built in two stages:

1. Manually through the AWS Management Console to develop practical understanding of each service.
2. Recreated with Terraform to make the infrastructure repeatable, version-controlled and easier to manage.

GitHub Actions automatically checks the Terraform configuration for formatting and validity whenever relevant changes are pushed.

## Architecture diagram

![Highly available AWS web application architecture](docs/architecture/aws-ha-webapp-architecture.png)

## Request flow

1. A user sends an HTTP request to the internet-facing Application Load Balancer.
2. The ALB listener accepts traffic on port 80.
3. The listener forwards the request to the application target group.
4. The target group checks each EC2 instance using the `/health` endpoint.
5. Requests are forwarded only to healthy targets.
6. The Auto Scaling Group maintains two EC2 instances across two Availability Zones.
7. Each EC2 instance runs the Flask application inside a Docker container using Gunicorn.

## Technologies used

| Area | Technology |
|---|---|
| Cloud platform | Amazon Web Services |
| Region | Europe (London), `eu-west-2` |
| Networking | Amazon VPC, public subnets, route tables and Internet Gateway |
| Traffic management | Application Load Balancer and target group |
| Compute | Amazon EC2 and EC2 Auto Scaling |
| Operating system | Amazon Linux 2023 |
| Containers | Docker |
| Application | Python, Flask and Gunicorn |
| Security | Security groups, IAM roles, IMDSv2 and Session Manager |
| Monitoring | Amazon CloudWatch metrics and alarms |
| Automation | Bash user data |
| Infrastructure as code | Terraform |
| Continuous integration | GitHub Actions |
| Version control | Git and GitHub |

## Architecture components

The completed architecture includes:

- A custom VPC
- Two public subnets in separate Availability Zones
- An Internet Gateway
- A public route table
- An internet-facing Application Load Balancer
- An HTTP listener on port 80
- A target group using `/health`
- An EC2 Auto Scaling Group
- Two Amazon Linux 2023 EC2 instances
- A Dockerised Flask and Gunicorn application
- Separate security groups for the ALB and EC2 instances
- An EC2 IAM role and instance profile
- AWS Systems Manager Session Manager
- CloudWatch alarms
- Bash user data for automatic instance configuration
- Terraform infrastructure code
- GitHub Actions Terraform validation

## Manual network design

The manual environment was deployed inside a custom VPC using:

```text
10.20.0.0/16
```

Two public subnets were created in separate Availability Zones:

| Subnet | CIDR | Availability Zone |
|---|---|---|
| `portfolio-public-subnet-1` | `10.20.1.0/24` | `eu-west-2a` |
| `portfolio-public-subnet-2` | `10.20.2.0/24` | `eu-west-2b` |

The public route table contained:

```text
10.20.0.0/16 → local
0.0.0.0/0 → portfolio-ha-igw
```

The local route allows resources inside the VPC to communicate. The default route sends external IPv4 traffic through the Internet Gateway.

## Terraform network design

The Terraform-managed environment uses a separate CIDR range to avoid conflicts with the manual deployment:

```text
10.30.0.0/16
```

The Terraform public subnets use:

| Subnet | CIDR | Availability Zone |
|---|---|---|
| Terraform public subnet 1 | `10.30.1.0/24` | `eu-west-2a` |
| Terraform public subnet 2 | `10.30.2.0/24` | `eu-west-2b` |

Terraform manages the VPC, Internet Gateway, public route table, default route and both route-table associations.

## Availability design

The application runs on two EC2 instances distributed across:

```text
eu-west-2a
eu-west-2b
```

The Application Load Balancer sends requests only to healthy application targets.

The Auto Scaling Group is configured with:

```text
Minimum capacity: 2
Desired capacity: 2
Maximum capacity: 2
```

This design provides:

- Multi-Availability-Zone resilience
- Load distribution
- Automatic instance replacement
- Application-level health checking
- Continued service when one instance fails

## Security design

The project separates public load-balancer traffic from application-server traffic.

### Application Load Balancer security group

The ALB security group allows:

- Inbound HTTP on port 80 from `0.0.0.0/0`
- Outbound traffic to application targets

### EC2 security group

The EC2 security group allows:

- Inbound HTTP on port 80 only from the ALB security group
- No inbound SSH access
- Outbound traffic for updates and AWS service communication

Using a security-group reference instead of a fixed IP address means only resources associated with the ALB security group can reach the application instances.

### Systems Manager access

The EC2 instances are managed through AWS Systems Manager Session Manager.

This means:

- Port 22 is not exposed
- SSH keys are not required
- Administrative access is centrally managed
- Sessions can use IAM-based permissions

### IAM role

The EC2 IAM role includes:

- `AmazonSSMManagedInstanceCore`
- `CloudWatchAgentServerPolicy`

The role provides temporary AWS credentials to the instances. No AWS access keys are stored inside the EC2 user-data script or Docker application.

### Instance metadata security

The Terraform launch template requires IMDSv2:

```hcl
metadata_options {
  http_endpoint = "enabled"
  http_tokens   = "required"
}
```

This provides stronger protection for access to EC2 instance metadata.

## Application design

The application uses:

- Python
- Flask
- Gunicorn
- Docker

Gunicorn runs the Flask application as the production WSGI server.

The Docker container exposes the application on port `8000`, while the EC2 host maps port `80` to the container:

```text
EC2 port 80 → Docker container port 8000
```

The application provides:

```text
/         Main application page
/health   Application health endpoint
```

A successful health response looks similar to:

```json
{
  "hostname": "854763218f40",
  "status": "healthy"
}
```

The hostname helps demonstrate that requests are being served by different containers or instances.

## Automated instance configuration

The EC2 launch template uses the Bash script located at:

```text
scripts/user-data.sh
```

When a new instance starts, the script:

1. Installs Docker.
2. Enables and starts the Docker service.
3. Creates the application files.
4. Builds the Docker image.
5. Starts the application container.
6. Configures the container to restart automatically.

This allows Auto Scaling replacement instances to configure themselves without manual intervention.

## Infrastructure as code

The complete AWS architecture was recreated using Terraform.

Terraform provisions:

- VPC
- Internet Gateway
- Public subnets
- Route table and routes
- Route-table associations
- ALB and EC2 security groups
- Security-group rules
- IAM role
- IAM policy attachments
- EC2 instance profile
- Amazon Linux 2023 AMI lookup
- EC2 launch template
- Application Load Balancer
- HTTP listener
- Target group
- Auto Scaling Group
- CloudWatch alarms

The Terraform code is organised into:

```text
terraform/
├── autoscaling.tf
├── compute.tf
├── iam.tf
├── load_balancing.tf
├── monitoring.tf
├── networking.tf
├── outputs.tf
├── providers.tf
├── security.tf
├── terraform.tfvars.example
└── variables.tf
```

The AWS provider version is constrained to ensure consistent behaviour across environments.

## Terraform workflow

Initialise Terraform:

```bash
cd terraform
terraform init
```

Check formatting:

```bash
terraform fmt -check -recursive
```

Validate the configuration:

```bash
terraform validate
```

Preview infrastructure changes:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

Destroy the infrastructure after testing:

```bash
terraform destroy
```

Terraform state files are excluded from Git because they can contain infrastructure details and potentially sensitive data.

## GitHub Actions

The workflow is located at:

```text
.github/workflows/terraform-checks.yml
```

It runs automatically when Terraform or workflow files are changed.

The workflow performs:

1. Repository checkout
2. Terraform installation
3. Terraform formatting check
4. Terraform initialisation without a remote backend
5. Terraform validation

The workflow does not run `terraform apply`, so AWS credentials are not stored in GitHub for this project.

The completed workflow passed successfully on GitHub Actions.

## Validation and testing

The manual and Terraform deployments were both validated through their Application Load Balancer DNS names.

### Application test

The application page loaded successfully through the ALB.

The health endpoint also returned a successful response:

```bash
curl "$(terraform output -raw application_url)/health"
```

Example response:

```json
{"hostname":"854763218f40","status":"healthy"}
```

This confirmed that:

- The ALB was reachable
- The listener forwarded traffic
- The target group contained a healthy target
- Docker started successfully
- Gunicorn and Flask were running
- The health endpoint responded with HTTP 200

### Multi-AZ test

The Terraform Auto Scaling Group launched two healthy EC2 instances:

| Availability Zone | Health | Lifecycle state |
|---|---|---|
| `eu-west-2a` | Healthy | InService |
| `eu-west-2b` | Healthy | InService |

This confirmed that the application was distributed across two Availability Zones.

### Load-balancing test

Multiple requests were sent through the ALB.

Different application hostnames were observed, confirming that traffic was distributed between application instances.

### Self-healing test

During the manual deployment, one EC2 instance was deliberately terminated while desired capacity remained at two.

Observed result:

- The application remained available through the remaining healthy target
- The Auto Scaling Group detected the missing capacity
- A replacement EC2 instance launched automatically
- User data installed Docker and started the application
- The replacement instance registered with the target group
- The new target became healthy in approximately four minutes

### Systems Manager test

An EC2 instance was accessed using Systems Manager Session Manager.

The test confirmed:

- No SSH port was required
- No private key was required
- The session ran as `ssm-user`
- Docker was running
- The local `/health` endpoint returned a successful response

### Terraform consistency test

After each deployment stage, the following command was used:

```bash
terraform plan
```

Terraform returned:

```text
No changes. Your infrastructure matches the configuration.
```

This confirmed that the real AWS infrastructure matched the Terraform configuration.

## Monitoring

Two CloudWatch alarms were created in both the manual and Terraform implementations.

| Alarm purpose | Metric | Condition |
|---|---|---|
| Healthy host count | `HealthyHostCount` | Lower than 2 for 2 consecutive 1-minute periods |
| High CPU utilisation | `CPUUtilization` | Greater than 70% for 2 consecutive 5-minute periods |

The healthy-host alarm detects a loss of redundancy before the application becomes completely unavailable.

The CPU alarm identifies sustained high utilisation across the Auto Scaling Group.

No notification action was configured for this portfolio version. A production implementation could connect the alarms to Amazon SNS.

## Deployment evidence

### Networking

![VPC resource map](docs/screenshots/01-vpc-resource-map.png)

![Public subnets](docs/screenshots/02-public-subnets.png)

![Public route table](docs/screenshots/03-public-route-table.png)

### Load balancing and availability

![Active Application Load Balancer](docs/screenshots/04-alb-active.png)

![Healthy target group](docs/screenshots/05-targets-healthy.png)

![Auto Scaling capacity](docs/screenshots/06-asg-capacity.png)

![Auto Scaling instances across Availability Zones](docs/screenshots/07-asg-multi-az.png)

### Monitoring and management

![CloudWatch alarms](docs/screenshots/08-cloudwatch-alarms.png)

![Session Manager validation](docs/screenshots/09-session-manager-validation.png)

### Application and resilience testing

![Application through ALB](docs/screenshots/10-application-alb.png)

![Load balancing across hostnames](docs/screenshots/11-load-balancing-hostname.png)

![Auto Scaling self-healing activity](docs/screenshots/12-asg-self-healing-activity.png)

## Run the application locally

Move into the application directory:

```bash
cd app
```

Build the Docker image:

```bash
docker build -t portfolio-ha-webapp:v1 .
```

Run the container:

```bash
docker run -d \
  --name portfolio-ha-webapp \
  -p 8080:8000 \
  portfolio-ha-webapp:v1
```

Test the health endpoint:

```bash
curl http://localhost:8080/health
```

Open the application:

```text
http://localhost:8080
```

Stop and remove the container:

```bash
docker stop portfolio-ha-webapp
docker rm portfolio-ha-webapp
```

## Cost controls

Cost controls used during the project included:

- AWS Budgets configured before deployment
- Small `t3.micro` EC2 instances
- Auto Scaling capacity restricted to two instances
- No NAT Gateway
- Detailed EC2 monitoring disabled
- An 8 GiB `gp3` root volume
- Manual resources paused after testing
- Terraform resources destroyed after validation
- Billing reviewed throughout the build

## Implementation progress

- [x] AWS account security and budget controls
- [x] Local Git repository
- [x] Dockerised Flask application
- [x] Bash user-data automation
- [x] Manual VPC and networking
- [x] Manual security groups and IAM role
- [x] Manual EC2 launch template
- [x] Manual target group
- [x] Manual Application Load Balancer
- [x] Manual Auto Scaling Group
- [x] Manual health and failover testing
- [x] Manual CloudWatch alarms
- [x] Systems Manager validation
- [x] Architecture diagram
- [x] Deployment screenshots
- [x] Terraform provider configuration
- [x] Terraform networking
- [x] Terraform security groups
- [x] Terraform IAM role and instance profile
- [x] Terraform launch template
- [x] Terraform Application Load Balancer and target group
- [x] Terraform Auto Scaling Group
- [x] Terraform CloudWatch alarms
- [x] GitHub Actions validation
- [x] GitHub repository documentation

## Key lessons learned

- A subnet becomes public through its route table, not through its name
- High availability requires resources across multiple Availability Zones
- Security-group references are more maintainable than hard-coded IP addresses
- IAM roles remove the need for credentials stored on EC2
- IMDSv2 improves protection for instance metadata
- Application health checks provide better validation than instance-status checks alone
- Auto Scaling provides self-healing even without a dynamic scaling policy
- User data allows replacement instances to configure themselves consistently
- Load balancers should route traffic only to healthy application targets
- Monitoring should detect loss of redundancy before total application failure
- Terraform makes infrastructure repeatable and reviewable
- Terraform state must not be committed to a public repository
- Provider versions should be constrained and locked
- GitHub Actions can validate infrastructure code without deploying it
- Infrastructure should be documented, tested and removed when no longer required

## Current limitations and future improvements

This version was designed for learning and portfolio demonstration.

Potential production improvements include:

- Private subnets for EC2 instances
- NAT Gateways or VPC endpoints for controlled outbound access
- HTTPS using AWS Certificate Manager
- HTTP-to-HTTPS redirection
- A custom domain using Route 53
- Container images stored in Amazon ECR
- CloudWatch application and Docker logs
- Amazon SNS alarm notifications
- Custom least-privilege IAM policies
- AWS WAF protection
- Automatic vulnerability scanning
- Remote Terraform state using Amazon S3
- Terraform state locking
- Separate development and production environments
- Automated application deployment
- Blue-green or rolling deployments
- Dynamic Auto Scaling policies
- Automated Terraform security scanning