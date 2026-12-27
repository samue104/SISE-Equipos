locals {
  table_name  = "ea2-prestamos"
  lambda_name = "ea2-sise-prestamos"
}
resource "aws_dynamodb_table" "prestamos" {
  name         = local.table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"
  attribute {
    name = "id"
    type = "S"
  }
}
resource "aws_iam_role" "lambda" {
  name = "${local.lambda_name}-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}
resource "aws_iam_role_policy" "lambda" {
  name = "${local.lambda_name}-least-privilege"
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["dynamodb:GetItem", "dynamodb:PutItem"], Resource = aws_dynamodb_table.prestamos.arn },
      { Effect = "Allow", Action = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"], Resource = "arn:aws:logs:*:*:log-group:/aws/lambda/${local.lambda_name}:*" }
    ]
  })
}
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/../lambda/app.py"
  output_path = "${path.module}/lambda-package.zip"
}
resource "aws_lambda_function" "prestamos" {
  function_name    = local.lambda_name
  role             = aws_iam_role.lambda.arn
  runtime          = var.lambda_runtime
  handler          = "app.handler"
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  timeout          = 15
  memory_size      = 128
  environment {
    variables = {
      TABLE_NAME   = aws_dynamodb_table.prestamos.name
      DDB_ENDPOINT = var.lambda_ddb_endpoint
      AWS_REGION   = var.aws_region
    }
  }
  depends_on = [aws_iam_role_policy.lambda]
}
resource "aws_api_gateway_rest_api" "prestamos" { name = "ea2-sise-api" }
resource "aws_api_gateway_resource" "health" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_rest_api.prestamos.root_resource_id
  path_part   = "health"
}
resource "aws_api_gateway_method" "health" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  resource_id   = aws_api_gateway_resource.health.id
  http_method   = "GET"
  authorization = "NONE"
}
resource "aws_api_gateway_integration" "health" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.health.id
  http_method             = aws_api_gateway_method.health.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}
resource "aws_api_gateway_resource" "prestamos" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_rest_api.prestamos.root_resource_id
  path_part   = "prestamos"
}
resource "aws_api_gateway_method" "create" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  resource_id   = aws_api_gateway_resource.prestamos.id
  http_method   = "POST"
  authorization = "NONE"
}
resource "aws_api_gateway_integration" "create" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.prestamos.id
  http_method             = aws_api_gateway_method.create.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}
resource "aws_api_gateway_resource" "prestamo_id" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  parent_id   = aws_api_gateway_resource.prestamos.id
  path_part   = "{id}"
}
resource "aws_api_gateway_method" "get" {
  rest_api_id        = aws_api_gateway_rest_api.prestamos.id
  resource_id        = aws_api_gateway_resource.prestamo_id.id
  http_method        = "GET"
  authorization      = "NONE"
  request_parameters = { "method.request.path.id" = true }
}
resource "aws_api_gateway_integration" "get" {
  rest_api_id             = aws_api_gateway_rest_api.prestamos.id
  resource_id             = aws_api_gateway_resource.prestamo_id.id
  http_method             = aws_api_gateway_method.get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}
resource "aws_lambda_permission" "apigateway" {
  statement_id  = "AllowApiGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.prestamos.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.prestamos.execution_arn}/*/*/*"
}
resource "aws_api_gateway_deployment" "dev" {
  rest_api_id = aws_api_gateway_rest_api.prestamos.id
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_method.health.id, aws_api_gateway_integration.health.id,
      aws_api_gateway_method.create.id, aws_api_gateway_integration.create.id,
      aws_api_gateway_method.get.id, aws_api_gateway_integration.get.id,
      aws_lambda_function.prestamos.source_code_hash
    ]))
  }
  depends_on = [
    aws_api_gateway_integration.health, aws_api_gateway_integration.create,
    aws_api_gateway_integration.get, aws_lambda_permission.apigateway
  ]
  lifecycle { create_before_destroy = true }
}
resource "aws_api_gateway_stage" "dev" {
  rest_api_id   = aws_api_gateway_rest_api.prestamos.id
  deployment_id = aws_api_gateway_deployment.dev.id
  stage_name    = "dev"
}
