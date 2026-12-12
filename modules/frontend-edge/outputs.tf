output "frontend_bucket_name" {
  description = "Name of the S3 bucket storing frontend static files"
  value       = aws_s3_bucket.frontend.bucket
}

output "frontend_bucket_arn" {
  description = "ARN of the S3 frontend bucket"
  value       = aws_s3_bucket.frontend.arn
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.main.id
}

output "cloudfront_domain_name" {
  description = "Domain name of the CloudFront distribution"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "frontend_url" {
  description = "HTTPS URL for accessing the frontend over CloudFront"
  value       = "https://${aws_cloudfront_distribution.main.domain_name}"
}
