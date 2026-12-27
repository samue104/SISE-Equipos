variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "aws_access_key" {
  type      = string
  default   = "test"
  sensitive = true
}
variable "aws_secret_key" {
  type      = string
  default   = "test"
  sensitive = true
}
variable "floci_endpoint" {
  description = "FLOCI endpoint accessible from Terraform host"
  type        = string
  default     = "http://localhost:14566"
}
variable "lambda_ddb_endpoint" {
  description = "DynamoDB endpoint resolved inside Lambda container"
  type        = string
  default     = "http://floci:4566"
}
variable "lambda_runtime" {
  type    = string
  default = "python3.12"
}
