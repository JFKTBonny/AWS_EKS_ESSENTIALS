variable "cidrBlocks" {
  description = "cidr blocks"
  type        = map(any)
  default = {
    internet = "0.0.0.0/0"
  }
}

variable "admin_cidr" {
  description = "Your public IP in CIDR form, for example 203.0.113.10/32"
  type        = string
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0))
    error_message = "admin_cidr must be a valid CIDR block, for example 203.0.113.10/32."
  }
}
