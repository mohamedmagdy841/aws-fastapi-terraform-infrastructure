output "vpc_id" {
  value = module.vpc.vpc_id
}

output "internet_gateway_id" {
  value = module.vpc.internet_gateway_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "media_bucket_name" {
  description = "Private S3 media bucket name"
  value       = module.media.bucket_name
}

output "media_bucket_arn" {
  description = "Private S3 media bucket ARN"
  value       = module.media.bucket_arn
}

output "cloudfront_distribution_id" {
  description = "Media CloudFront distribution ID"
  value       = module.media.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "Media CloudFront distribution hostname"
  value       = module.media.cloudfront_domain_name
}

output "cdn_domain" {
  description = "CDN_DOMAIN value expected by the FastAPI app"
  value       = module.media.cdn_domain
}
