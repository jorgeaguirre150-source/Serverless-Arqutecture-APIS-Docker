output "vpc_id" {
  value = aws_vpc.main.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "data_bucket" {
  value = aws_s3_bucket.data.id
}
