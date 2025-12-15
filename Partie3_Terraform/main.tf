terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
  }
}

provider "local" {}

resource "local_file" "run_script" {
  content  = <<EOT
#!/bin/bash
bash ../Partie1/create_users.sh students-inf-361
EOT
  filename = "${path.module}/run_create_users.sh"
  file_permission = "0755"
}

output "script_file" {
  value = local_file.run_script.filename
}

