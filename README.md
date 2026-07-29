# Highly Available Docker Web Application on AWS

## Project goal

This project demonstrates how to design, deploy, monitor and test a highly available Dockerised web application on AWS.

The infrastructure was first created manually in the AWS Management Console to build practical understanding. It will then be recreated with Terraform and validated using GitHub Actions.

## Architecture diagram

![Highly available AWS web application architecture](docs/architecture/aws-ha-webapp-architecture.png)

### Request flow

1. A user sends an HTTP request to the Application Load Balancer.
2. The ALB listener accepts traffic on port 80.
3. The listener forwards the request to `portfolio-web-tg`.
4. The target group checks the `/health` endpoint and routes traffic only to healthy EC2 instances.
5. The Auto Scaling Group maintains two EC2 instances across two Availability Zones.
6. Each instance runs the Flask application inside a Docker container using Gunicorn.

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
| Security | Security groups, IAM roles and Systems Manager Session Manager |
| Monitoring | Amazon CloudWatch metrics and alarms |
| Automation | Bash user data |
| Version control | Git and GitHub |
| Infrastructure as code | Terraform — planned |
| Continuous integration | GitHub Actions — planned |

## Network design

The application was deployed inside a custom VPC using the CIDR block `10.20.0.0/16`.

Two public subnets were created in separate Availability Zones:

| Subnet | CIDR | Availability Zone |
|---|---|---|
| `portfolio-public-subnet-1` | `10.20.1.0/24` | `eu-west-2a` |
| `portfolio-public-subnet-2` | `10.20.2.0/24` | `eu-west-2b` |

Both subnets use a public route table containing:

```text
10.20.0.0/16 → local
0.0.0.0/0 → portfolio-ha-igw
```

The local route enables communication within the VPC. The default route sends external IPv4 traffic through the Internet Gateway.

## Security design

The project separates public load-balancer access from application-server access.

### Application Load Balancer security group

`portfolio-alb-sg` allows:

- Inbound HTTP on port 80 from `0.0.0.0/0`
- Outbound traffic to application targets

### EC2 security group

`portfolio-ec2-sg` allows:

- Inbound HTTP on port 80 only from `portfolio-alb-sg`
- No inbound SSH access
- Outbound connectivity for updates and AWS service communication

The EC2 instances are managed using AWS Systems Manager Session Manager. This avoids exposing SSH port 22 and removes the need to manage private SSH keys.

The `portfolio-ec2-role` IAM role provides temporary permissions through:

- `AmazonSSMManagedInstanceCore`
- `CloudWatchAgentServerPolicy`

No long-lived AWS access keys are stored on the instances.

## Planned architecture

The application will use:

* A custom AWS VPC
* Two public subnets in different Availability Zones
* An Internet Gateway and public route table
* An internet-facing Application Load Balancer
* A target group with application health checks
* An EC2 Auto Scaling Group
* Amazon Linux EC2 instances
* A Dockerised web application
* Least-privilege security groups
* IAM roles for EC2 management and monitoring
* AWS Systems Manager Session Manager
* Amazon CloudWatch metrics and alarms
* Bash user data for automated instance configuration

## Availability design

The application will run on at least two EC2 instances distributed across two Availability Zones. The Application Load Balancer will send requests only to available application targets, while the Auto Scaling Group will maintain the required instance capacity.

## Security approach

* No public SSH access
* EC2 application traffic allowed only from the load balancer
* Administrative access through AWS Systems Manager
* IAM roles instead of credentials stored on EC2
* No secrets committed to Git
* Security groups configured using least privilege

## Cost controls

* AWS Budgets configured before infrastructure deployment
* Small EC2 instance types used for testing
* Auto Scaling capacity restricted during initial development
* No NAT Gateway in the first version
* Resources deleted after testing
* Billing reviewed throughout the build

## Implementation stages

- [x] Stage 2 — VPC creation
- [x] Stage 3 — Subnets, Internet Gateway and routing
- [x] Stage 4 — Security groups and IAM
- [x] Stage 5 — Docker application
- [x] Stage 6 — Launch template and user data
- [x] Stage 7 — Target group and health checks
- [x] Stage 8 — Application Load Balancer
- [x] Stage 9 — Auto Scaling Group


## Current architecture

The manual AWS deployment is now operational in the Europe (London) Region.

The environment currently includes:

- A custom VPC using `10.20.0.0/16`
- Two public subnets across `eu-west-2a` and `eu-west-2b`
- An Internet Gateway and public route table
- An internet-facing Application Load Balancer
- A target group using the `/health` endpoint
- An Auto Scaling Group maintaining two EC2 instances
- Amazon Linux 2023 instances running the Dockerised Flask application
- EC2 instances accepting HTTP traffic only from the ALB security group
- Systems Manager and CloudWatch permissions through an EC2 IAM role

The application has been tested successfully through the ALB DNS name, and requests have been served by instances in both Availability Zones.

## Validation and testing

The deployment was validated through the Application Load Balancer DNS name.

### Load balancing test

Multiple requests were sent to the `/health` endpoint. Responses showed different EC2 hostnames, confirming that the Application Load Balancer distributed traffic across instances in both Availability Zones.

### Self-healing test

One EC2 instance was deliberately terminated while the Auto Scaling Group desired capacity remained at two.

Observed result:

- The application remained available through the remaining healthy target
- The Auto Scaling Group detected the missing capacity
- A replacement EC2 instance launched automatically
- The user-data script installed Docker and started the application
- The replacement registered with the target group
- The new target became healthy in approximately four minutes

### Systems Manager test

An EC2 instance was accessed using Systems Manager Session Manager.

The test confirmed:

- No SSH port was required
- No private key was required
- The session ran as `ssm-user`
- The Docker container was running
- The local `/health` endpoint returned a successful response

## Monitoring

Two CloudWatch alarms were created:

| Alarm | Metric | Condition |
|---|---|---|
| `portfolio-healthy-host-count-low` | `HealthyHostCount` | Lower than 2 for 2 consecutive 1-minute periods |
| `portfolio-asg-cpu-high` | `CPUUtilization` | Greater than 70% for 2 consecutive 5-minute periods |

The healthy-host alarm detects a loss of redundancy before the application becomes completely unavailable.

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

Build the Docker image:

```bash
cd app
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

## Key lessons learned

- A subnet becomes public through its route table, not through its name
- High availability requires resources across multiple Availability Zones
- Security-group references are more maintainable than hard-coded IP addresses
- IAM roles remove the need for long-lived credentials on EC2
- Application health checks are more useful than checking only whether an instance is running
- Auto Scaling can provide self-healing even without a dynamic scaling policy
- User data allows replacement instances to configure themselves consistently
- Monitoring should detect loss of redundancy before total application failure
- Infrastructure should be documented and tested, not merely deployed

## Current limitations and future improvements

The current version is designed for learning and portfolio demonstration.

Production improvements would include:

- Private subnets for EC2 instances
- NAT Gateways or VPC endpoints for controlled outbound access
- HTTPS using AWS Certificate Manager
- A custom domain using Route 53
- Container images stored in Amazon ECR
- Centralised CloudWatch log collection
- Custom IAM policies instead of relying only on AWS-managed policies
- Automated deployment through a CI/CD pipeline
- Infrastructure fully managed with Terraform
