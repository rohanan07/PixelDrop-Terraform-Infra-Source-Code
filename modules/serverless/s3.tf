resource "aws_s3_bucket" "wallpapers" {
  bucket = "${var.environment}-${var.project}-wallpapers-bucket-rohan-4321"
  tags = {
    Name = "${var.environment}-${var.project}-wallpapers"
  }
}

resource "aws_s3_bucket_ownership_controls" "wallpapers_ownership" {
  bucket = aws_s3_bucket.wallpapers.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "wallpapers_public_block" {
  bucket                  = aws_s3_bucket.wallpapers.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "allow_cloudfront" {
  bucket = aws_s3_bucket.wallpapers.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontServicePrincipalReadOnly"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.wallpapers.arn}/*"
        Condition = {
          StringEquals = {
            # Security rule: Only THIS specific CloudFront distribution can access the files
            "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn
          }
        }
      }
    ]
  })
}