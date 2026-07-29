variable "aws_region" {
  description = "AWS region used for the deployment."
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging."
  type        = string
  default     = "portfolio-ha"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "portfolio"
}
