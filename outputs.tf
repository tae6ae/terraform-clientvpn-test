output "vpn_endpoint_id" {
  description = "The ID of the Client VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.this.id
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "client_cert_pem" {
  description = "The client certificate in PEM format"
  value       = tls_locally_signed_cert.client.cert_pem
  sensitive   = true
}

output "client_private_key_pem" {
  description = "The client private key in PEM format"
  value       = tls_private_key.client.private_key_pem
  sensitive   = true
}
