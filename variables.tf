variable "tenancy_ocid" {
  description = "OCID of the tenancy"
  type        = string
  nullable    = false
}

variable "region" {
  description = "Region for resources"
  type        = string
  nullable    = false
}

variable "name" {
  description = "Display name for resources"
  type        = string
  nullable    = false
  default     = "OCI Free Compute Maximal"
}

variable "cidr_block" {
  description = "CIDR block of the VCN"
  type        = string
  default     = null

  validation {
    condition = (
      var.cidr_block == null ?
      true :
      alltrue(
        [
          can(cidrsubnet(var.cidr_block, 2, 0)),
          cidrhost(var.cidr_block, 0) == split("/", var.cidr_block)[0],
        ]
      )
    )
    error_message = "The value of cidr_block variable must be a valid CIDR address with a prefix no greater than 30."
  }
}

variable "allowed_ip" {
  description = "IPv4 address or CIDR block that inbound connections are restricted to; if not specified, they are allowed from any address"
  type        = string
  default     = null

  # An empty string is rejected so that a failed address lookup cannot leave the instances open to any address.
  validation {
    condition = (
      var.allowed_ip == null ?
      true :
      can(cidrnetmask(strcontains(var.allowed_ip, "/") ? var.allowed_ip : "${var.allowed_ip}/32")) &&
      try(cidrhost(strcontains(var.allowed_ip, "/") ? var.allowed_ip : "${var.allowed_ip}/32", 0) == split("/", var.allowed_ip)[0], false)
    )
    error_message = "The value of allowed_ip variable must be a valid IPv4 address (such as 203.0.113.7) or CIDR block (such as 203.0.113.0/24)."
  }
}

variable "ssh_public_key" {
  description = "Public key to be used for SSH access to compute instances"
  type        = string
  nullable    = false
}
