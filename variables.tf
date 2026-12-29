variable "aws_region" { type = string
    default = "us-east-1"
  }
variable "env" { type = string }
variable "eks_name" { type = string
    default = "myeks"
  }
variable "eks_version" { type = string }
variable "vpc_cidr" { type = string
    default = "10.0.0.0/16"
  }
variable "private_subnet_cidrs" { type = list(string)
    default = ["10.0.0.0/19", "10.0.32.0/19"]
  }
variable "public_subnet_cidrs" { type = list(string)
    default = ["10.0.64.0/19", "10.0.96.0/19"]
  }
variable "node_instance_type" { type = string
    default = "t3.medium"
  }
variable "node_desired_size" { type = number
    default = 2
  }
variable "node_min_size" { type = number
    default = 1
  }
variable "node_max_size" { type = number
    default = 3
  }
variable "eks_public_access_cidrs" { type = list(string) }
variable "db_instance_class" { type = string
    default = "db.t3.micro"
  }
variable "db_allocated_storage" { type = number
    default = 20
  }
variable "db_multi_az" { type = bool
    default = false
  }
variable "db_deletion_protection" { type = bool
    default = false
  }
variable "db_skip_final_snapshot" { type = bool
    default = true
  }
