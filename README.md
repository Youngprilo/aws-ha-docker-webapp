# Highly Available Docker Web Application on AWS

## Project status

**Current stage:** Stage 1 — Account safety, cost controls and repository setup

## Project goal

This project demonstrates how to design, deploy, monitor and test a highly available Dockerised web application on AWS.

The infrastructure will first be created manually in the AWS Management Console to build practical understanding. It will then be recreated with Terraform and validated using GitHub Actions.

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

* [x] Stage 1 — Account safety, budgets and repository
* [ ] Stage 2 — VPC creation
* [ ] Stage 3 — Subnets, Internet Gateway and routing
* [ ] Stage 4 — Security groups and IAM
* [ ] Stage 5 — Docker application
* [ ] Stage 6 — Launch template and user data
* [ ] Stage 7 — Target group and health checks
* [ ] Stage 8 — Application Load Balancer
* [ ] Stage 9 — Auto Scaling Group
* [ ] Stage 10 — CloudWatch monitoring
* [ ] Stage 11 — Failover testing
* [ ] Stage 12 — Architecture diagram and final documentation
* [ ] Stage 13 — Resource cleanup
* [ ] Stage 14 — Terraform implementation
* [ ] Stage 15 — GitHub Actions workflow

## Current architecture

No application infrastructure has been deployed yet. Account security and cost controls are being completed before resource creation.
