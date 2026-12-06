variable "aws_region" {
  description = "AWS region for the S3 bucket"
  type        = string
  default     = "eu-north-1"
}

variable "bucket_prefix" {
  description = "Prefix for the S3 bucket name (a random suffix is appended)"
  type        = string
  default     = "mywebapp-bucket"
}
