output "aws_account_id" {
  description = "AWS account in which Terraform is authenticated."
  value       = data.aws_caller_identity.current.account_id
}

output "aws_region" {
  description = "AWS region used by the provider."
  value       = var.aws_region
}

output "vpc_id" {
  description = "ID of the Terraform-managed VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets."
  value = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]
}

output "public_route_table_id" {
  description = "ID of the public route table."
  value       = aws_route_table.public.id
}

output "alb_security_group_id" {
  description = "Security group attached to the Application Load Balancer."
  value       = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  description = "Security group attached to the EC2 instances."
  value       = aws_security_group.ec2.id
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role used by EC2 instances."
  value       = aws_iam_role.ec2.name
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 IAM instance profile."
  value       = aws_iam_instance_profile.ec2.name
}

output "amazon_linux_2023_ami_id" {
  description = "Amazon Linux 2023 AMI selected through the SSM public parameter."
  value       = nonsensitive(data.aws_ssm_parameter.amazon_linux_2023.value)
}

output "launch_template_id" {
  description = "ID of the EC2 launch template."
  value       = aws_launch_template.web.id
}

output "launch_template_latest_version" {
  description = "Latest version of the EC2 launch template."
  value       = aws_launch_template.web.latest_version
}

output "target_group_arn" {
  description = "ARN of the web target group."
  value       = aws_lb_target_group.web.arn
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer."
  value       = aws_lb.web.arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer."
  value       = aws_lb.web.dns_name
}

output "application_url" {
  description = "HTTP URL of the deployed application."
  value       = "http://${aws_lb.web.dns_name}"
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group."
  value       = aws_autoscaling_group.web.name
}

output "autoscaling_group_arn" {
  description = "ARN of the Auto Scaling Group."
  value       = aws_autoscaling_group.web.arn
}
