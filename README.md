# Highly Available Docker Web Application on AWS

## Project status

**Current stage:** Stage 11 — Application deployed successfully behind an ALB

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
