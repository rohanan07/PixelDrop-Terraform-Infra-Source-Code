data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.module}/lambda_src"
  output_path = "${path.module}/lambda_function.zip"
}

resource "aws_lambda_function" "image_processor" {
  function_name    = "${var.environment}-${var.project}-image-processor"
  role             = aws_iam_role.lambda_exec_role.arn
  
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  handler          = "index.handler"
  
  runtime          = "nodejs20.x"
  timeout          = 15 
  memory_size      = 256 

  environment {
    variables = {
      S3_BUCKET_NAME = aws_s3_bucket.wallpapers.bucket
    }
  }
}

resource "aws_lambda_permission" "allow_s3_to_invoke" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.image_processor.arn
  principal     = "s3.amazonaws.com"
  
  source_arn    = aws_s3_bucket.wallpapers.arn
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.wallpapers.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.image_processor.arn
    
    events              = ["s3:ObjectCreated:*"]
    
    filter_prefix       = "originals/"
  }

  depends_on = [aws_lambda_permission.allow_s3_to_invoke]
}