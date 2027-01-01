provider "aws" {
  region = "us-east-1"
}

# 1. Empaqueta el código Python en un ZIP automáticamente
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "lambda.zip"
}

# 2. Rol de permisos mínimo para que Lambda exista
resource "aws_iam_role" "iam_lambda" {
  name = "rol_lambda_simple_gh"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# 3. Crea la función Lambda y sube el ZIP
resource "aws_lambda_function" "mi_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  function_name    = "lambda-hola-mundo"
  role             = aws_iam_role.iam_lambda.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.12"
}

# 4. Le asigna una URL pública directa (sin API Gateway)
resource "aws_lambda_function_url" "url_publica" {
  function_name      = aws_lambda_function.mi_lambda.function_name
  authorization_type = "NONE"
}

# 4.1 Permite que cualquiera pueda invocar la URL pública (necesario para curl)
resource "aws_lambda_permission" "url_publica_permiso" {
  statement_id           = "AllowPublicFunctionURL"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.mi_lambda.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# 5. Exporta la URL para que GitHub Actions la lea
output "lambda_url" {
  value = aws_lambda_function_url.url_publica.function_url
}
