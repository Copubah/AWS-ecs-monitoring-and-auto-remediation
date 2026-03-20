output "lambda_function_arn" {
  description = "ARN of the self-healing Lambda function"
  value       = aws_lambda_function.healer.arn
}

output "lambda_function_name" {
  description = "Name of the self-healing Lambda function"
  value       = aws_lambda_function.healer.function_name
}
