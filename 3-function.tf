resource "aws_lambda_function" "api_lambda_node" {
  filename      = data.archive_file.example_node.output_path
  function_name = "api_lambda_node"
  role          = aws_iam_role.api_lambda_example.arn
  handler = "chewbacca-node-lambda.handler"
  code_sha256   = data.archive_file.example_node.output_base64sha256
  
  runtime = "nodejs24.x"  
  }

  resource "aws_lambda_function" "api_lambda_python" {
  filename      = data.archive_file.example_python.output_path
  function_name = "api_lambda_python"
  role          = aws_iam_role.api_lambda_example.arn
  handler       = "chewbacca-python-lambda.lambda_handler"
  code_sha256   = data.archive_file.example_python.output_base64sha256

  runtime = "python3.14"  
  }

# Archive File
  data "archive_file" "example_node" {
  type        = "zip"
  source_file = "./scr/chewbacca-node-lambda.js"
  output_path = "./lambda/node.zip"
}
data "archive_file" "example_python" {
  type        = "zip"
  source_file = "./scr/chewbacca-python-lambda.py"
  output_path = "./lambda/python.zip"
}