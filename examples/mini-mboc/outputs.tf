output "vpc_id" {
  description = "ID of the lab VPC."
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = aws_subnet.private[*].id
}

output "data_bucket" {
  description = "Name of the application data bucket."
  value       = aws_s3_bucket.data.id
}
