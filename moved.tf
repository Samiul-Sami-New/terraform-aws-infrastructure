# Moved blocks: tell Terraform that existing resources were moved into modules,
# so it updates their state address instead of destroying and recreating them.

# Network
moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.main
}

moved {
  from = aws_subnet.public
  to   = module.network.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.network.aws_subnet.private
}

moved {
  from = aws_internet_gateway.main
  to   = module.network.aws_internet_gateway.main
}

moved {
  from = aws_route_table.public
  to   = module.network.aws_route_table.public
}

moved {
  from = aws_route_table_association.public
  to   = module.network.aws_route_table_association.public
}

moved {
  from = aws_route_table.private
  to   = module.network.aws_route_table.private
}

moved {
  from = aws_route_table_association.private
  to   = module.network.aws_route_table_association.private
}

# Security
moved {
  from = aws_security_group.web
  to   = module.security.aws_security_group.web
}

moved {
  from = aws_vpc_security_group_ingress_rule.http
  to   = module.security.aws_vpc_security_group_ingress_rule.http
}

moved {
  from = aws_vpc_security_group_egress_rule.https
  to   = module.security.aws_vpc_security_group_egress_rule.https
}

# Compute
moved {
  from = aws_iam_role.ec2_ssm
  to   = module.compute.aws_iam_role.ec2_ssm
}

moved {
  from = aws_iam_role_policy_attachment.ec2_ssm
  to   = module.compute.aws_iam_role_policy_attachment.ec2_ssm
}

moved {
  from = aws_iam_instance_profile.ec2_ssm
  to   = module.compute.aws_iam_instance_profile.ec2_ssm
}

moved {
  from = aws_instance.web
  to   = module.compute.aws_instance.web
}
