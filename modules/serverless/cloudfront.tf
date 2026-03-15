resource "aws_cloudfront_origin_access_control" "s3_oac" {
  name                              = "${var.environment}-${var.project}-oac"
  description                       = "OAC for PixelDrop Wallpapers S3 Bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "CDN for PixelDrop Wallpapers"
  
  origin {
    domain_name              = aws_s3_bucket.wallpapers.bucket_regional_domain_name
    origin_id                = aws_s3_bucket.wallpapers.id
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_oac.id
  }

  price_class         = "PriceClass_200"

  # Default rules for serving the images
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = aws_s3_bucket.wallpapers.id

    # Force HTTPS for mobile app security
    viewer_protocol_policy = "redirect-to-https"
    
    # AWS Managed Caching Policy (Optimized for S3)
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" 
  }

  # No geographic restrictions (serve globally)
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name = "${var.environment}-${var.project}-cdn"
  }
}