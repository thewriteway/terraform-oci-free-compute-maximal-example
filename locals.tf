locals {
  inbound_source = (
    var.allowed_ip == null ? "0.0.0.0/0" :
    strcontains(var.allowed_ip, "/") ? var.allowed_ip :
    "${var.allowed_ip}/32"
  )

  protocol_number = {
    icmp   = 1
    icmpv6 = 58
    tcp    = 6
    udp    = 17
  }

  instance = {
    ubuntu = {
      shape                    = "VM.Standard.E2.1.Micro"
      operating_system         = "Canonical Ubuntu"
      operating_system_version = "24.04"
      user_data = {
        runcmd = ["apt-get remove --quiet --assume-yes --purge apparmor"]
      }
    }
    oracle = {
      shape                    = "VM.Standard.A1.Flex"
      operating_system         = "Oracle Linux"
      operating_system_version = "10"
      user_data = {
        runcmd = ["grubby --args selinux=0 --update-kernel ALL"]
      }
    }
  }
}
