variable "resource_group_name" {
  description = "Resource group KodeKloud created (changes every session)"
  type        = string
}

variable "cluster_name" {
  type    = string
  default = "democluster"
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "node_count" {
  type    = number
  default = 1

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 2
    error_message = "The playground allows 1 or 2 nodes."
  }
}
