variable "project-name" {
  type        = string
  default     = "ecs-project-genea"
  description = "Name of the project used to tag resources"
}

variable "azs" {
  type    = list(string)
}

variable "vpc-cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type    = list(string)
}

variable "private_subnet_cidrs" {
  type    = list(string)
}

variable "rt-cidr_block" {
  type    = string
  default = "0.0.0.0/0"
}
