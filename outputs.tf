output "ubuntu_public_ips" {
  description = "Ephemeral public IP addresses of the Ubuntu instances (log in as user ubuntu)"
  value       = oci_core_instance.ubuntu[*].public_ip
}

output "oracle_linux_public_ip" {
  description = "Reserved public IP address of the Oracle Linux instance (log in as user opc)"
  value       = oci_core_public_ip.this.ip_address
}
