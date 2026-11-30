output "bucket_name" {
  description = "S3 bucket name used by the application"
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "S3 bucket ARN for IAM policies"
  value       = aws_s3_bucket.this.arn
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.this.id
}

output "cloudfront_domain_name" {
  description = "CloudFront distribution hostname"
  value       = aws_cloudfront_distribution.this.domain_name
}

output "cdn_domain" {
  description = "CDN domain value expected by the FastAPI app"
  value       = "https://${aws_cloudfront_distribution.this.domain_name}"
}
