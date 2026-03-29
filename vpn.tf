resource "aws_cloudwatch_log_group" "vpn" {
  name              = "/aws/vpn/client-vpn-endpoint"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_stream" "vpn" {
  name           = "client-vpn-log-stream"
  log_group_name = aws_cloudwatch_log_group.vpn.name
}

resource "aws_ec2_client_vpn_endpoint" "this" {
  description            = "Client VPN endpoint example"
  server_certificate_arn = aws_acm_certificate.server.arn
  client_cidr_block      = var.client_cidr_block
  split_tunnel           = true
  transport_protocol     = "udp"
  vpn_port               = 443

  authentication_options {
    type                       = "certificate-authentication"
    root_certificate_chain_arn = aws_acm_certificate.ca.arn
  }

  connection_log_options {
    enabled               = true
    cloudwatch_log_group  = aws_cloudwatch_log_group.vpn.name
    cloudwatch_log_stream = aws_cloudwatch_log_stream.vpn.name
  }

  security_group_ids = [aws_security_group.vpn_access.id]
  vpc_id             = aws_vpc.main.id

  tags = {
    Name = "example-client-vpn"
  }
}

resource "aws_ec2_client_vpn_network_association" "this" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  subnet_id              = aws_subnet.vpn_assoc.id
}

# Group-based authorization rules
# NOTE: To use access_group_id, an Identity Provider (AD/SAML) must be configured.
# With mutual authentication only, group-based rules are not supported.
resource "aws_ec2_client_vpn_authorization_rule" "group_access" {
  for_each               = var.group_access_rules
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  target_network_cidr    = each.value
  access_group_id        = each.key # ID from your Identity Provider
  description            = "Allow access for group: ${each.key}"
}

# (Optional) Authorization rule to allow access to the internet
# You would also need a route in the Client VPN for this.
resource "aws_ec2_client_vpn_authorization_rule" "internet_access" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  target_network_cidr    = "0.0.0.0/0"
  authorize_all_groups   = true
}

resource "aws_ec2_client_vpn_route" "internet_route" {
  client_vpn_endpoint_id = aws_ec2_client_vpn_endpoint.this.id
  destination_cidr_block = "0.0.0.0/0"
  target_vpc_subnet_id   = aws_ec2_client_vpn_network_association.this.subnet_id
}
