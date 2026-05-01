################ *Rest API* #############

resource "aws_api_gateway_rest_api" "api_gateway_node" {
  name = "api_lambda_node"
}

resource "aws_api_gateway_rest_api" "api_gateway_python" {
  name = "api_lambda_python"
}

################### *Resource* ##########

resource "aws_api_gateway_resource" "api_resource_node" {
  parent_id   = aws_api_gateway_rest_api.api_gateway_node.root_resource_id
  path_part   = "api_resource_node"
  rest_api_id = aws_api_gateway_rest_api.api_gateway_node.id
}

resource "aws_api_gateway_resource" "api_resource_python" {
  parent_id   = aws_api_gateway_rest_api.api_gateway_python.root_resource_id
  path_part   = "api_resource_node"
  rest_api_id = aws_api_gateway_rest_api.api_gateway_python.id
}

################### *Method* ##############
resource "aws_api_gateway_method" "api_method_node" {
  authorization = "NONE"
  http_method   = "GET"
  resource_id   = aws_api_gateway_resource.api_resource_node.id
  rest_api_id   = aws_api_gateway_rest_api.api_gateway_node.id
}

resource "aws_api_gateway_method" "api_method_python" {
  authorization = "NONE"
  http_method   = "GET"
  resource_id   = aws_api_gateway_resource.api_resource_python.id
  rest_api_id   = aws_api_gateway_rest_api.api_gateway_python.id
}

################ *Intergration* #########
resource "aws_api_gateway_integration" "integration_node" {
  rest_api_id             = aws_api_gateway_rest_api.api_gateway_node.id
  resource_id             = aws_api_gateway_resource.api_resource_node.id
  http_method             = aws_api_gateway_method.api_method_node.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.api_lambda_node.invoke_arn
}

resource "aws_api_gateway_integration" "integration_python" {
  rest_api_id             = aws_api_gateway_rest_api.api_gateway_python.id
  resource_id             = aws_api_gateway_resource.api_resource_python.id
  http_method             = aws_api_gateway_method.api_method_python.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.api_lambda_python.invoke_arn
}

################# *Deployment* ####################

resource "aws_api_gateway_deployment" "api_deployment_node" {
  rest_api_id = aws_api_gateway_rest_api.api_gateway_node.id

  triggers = {
    # NOTE: The configuration below will satisfy ordering considerations,
    #       but not pick up all future REST API changes. More advanced patterns
    #       are possible, such as using the filesha1() function against the
    #       Terraform configuration file(s) or removing the .id references to
    #       calculate a hash against whole resources. Be aware that using whole
    #       resources will show a difference after the initial implementation.
    #       It will stabilize to only change when resources change afterwards.
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.api_resource_node.id,
      aws_api_gateway_method.api_method_node.id,
      aws_api_gateway_integration.integration_node.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_deployment" "api_deployment_python" {
  rest_api_id = aws_api_gateway_rest_api.api_gateway_python.id

  triggers = {
    # NOTE: The configuration below will satisfy ordering considerations,
    #       but not pick up all future REST API changes. More advanced patterns
    #       are possible, such as using the filesha1() function against the
    #       Terraform configuration file(s) or removing the .id references to
    #       calculate a hash against whole resources. Be aware that using whole
    #       resources will show a difference after the initial implementation.
    #       It will stabilize to only change when resources change afterwards.
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.api_resource_python.id,
      aws_api_gateway_method.api_method_python.id,
      aws_api_gateway_integration.integration_python.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

################ *Stage* ##########################

resource "aws_api_gateway_stage" "stage_node" {
  deployment_id = aws_api_gateway_deployment.api_deployment_node.id
  rest_api_id   = aws_api_gateway_rest_api.api_gateway_node.id
  stage_name    = "stage_node"
}

resource "aws_api_gateway_stage" "stage_python" {
  deployment_id = aws_api_gateway_deployment.api_deployment_python.id
  rest_api_id   = aws_api_gateway_rest_api.api_gateway_python.id
  stage_name    = "stage_python"
}