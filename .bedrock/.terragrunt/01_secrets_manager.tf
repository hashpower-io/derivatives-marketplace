################################################################################
# SECRETS MANAGER
################################################################################
# AWS Secrets Manager resources for sensitive variables

# IAM policy to allow ECS task execution role to read service secrets
resource "aws_iam_policy" "derivatives_marketplace_secret_access" {
  count       = (var.create_core) ? 1 : 0
  provider    = aws.use1
  name        = "${local.shortname}-secret-access-${substr(var.account_shortname, 8, 3)}"
  description = "Allow ECS tasks to read Derivatives Marketplace secrets from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = compact([
          var.create_core ? aws_secretsmanager_secret.perps_keeper.arn : "",
          var.create_core ? aws_secretsmanager_secret.market_maker.arn : ""
        ])
      }
    ]
  })

  tags = merge(
    var.default_tags,
    var.foundation_tags,
    {
      Name       = "Derivatives Marketplace Secret Access Policy",
      Capability = null,
    },
  )
}

# Attach the policy to the bedrock foundation role
resource "aws_iam_role_policy_attachment" "derivatives_marketplace_secret_access" {
  count      = (var.create_core) ? 1 : 0
  provider   = aws.use1
  role       = "bedrock-foundation-role"
  policy_arn = aws_iam_policy.derivatives_marketplace_secret_access[0].arn
}


################################################################################
# Keeper Secrets
################################################################################
# Separate secret for Perps Keeper 
# Contains private key and ETH node URL (sensitive trading credentials)

resource "aws_secretsmanager_secret" "perps_keeper" {
  name        = "perps-keeper-secrets-v3-${substr(var.account_shortname, 8, 3)}"
  description = "Secrets for Keeper trading service (private key and ETH node URL)"
  tags = merge(var.default_tags, var.foundation_tags, {
    Name = "perps-keeper-secrets-v3-${substr(var.account_shortname, 8, 3)}"
  })
}


################################################################################
# Market Maker Secrets
################################################################################
# Separate secret for Market Maker
# Contains private key and ETH node URL (sensitive trading credentials)

resource "aws_secretsmanager_secret" "market_maker" {
  name        = "perps-mktmkr-secrets-v1-${substr(var.account_shortname, 8, 3)}"
  description = "Secrets for Perps MktMkr trading service (private key and ETH node URL)"
  tags = merge(var.default_tags, var.foundation_tags, {
    Name = "perps-mktmkr-secrets-v1-${substr(var.account_shortname, 8, 3)}"
  })
}

