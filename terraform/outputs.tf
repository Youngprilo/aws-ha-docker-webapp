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
