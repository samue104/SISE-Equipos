output "table_name" { value = aws_dynamodb_table.prestamos.name }
output "lambda_name" { value = aws_lambda_function.prestamos.function_name }
output "api_id" { value = aws_api_gateway_rest_api.prestamos.id }
output "stage_name" { value = aws_api_gateway_stage.dev.stage_name }
output "frontend_api_base_url" {
  value = "http://floci:4566/restapis/${aws_api_gateway_rest_api.prestamos.id}/dev/_user_request_"
}
output "kubernetes_api_base_url" {
  value = "http://host.docker.internal:14566/restapis/${aws_api_gateway_rest_api.prestamos.id}/dev/_user_request_"
}
