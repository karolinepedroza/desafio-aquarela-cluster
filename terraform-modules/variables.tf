 
variable "region" {
  description = "region eks"
  type        = string
  default     = "us-east-1"
}

variable "cidr" {
description = "CIDR vpc"    
type = string
default = "10.10.0.0/16"
}

variable "vpc_name" {
description = "vpc name"
  type        = string
  default     = "desafio-aquarela"
}
 


