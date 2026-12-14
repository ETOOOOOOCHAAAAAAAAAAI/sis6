variable "vm_name" {
  type    = string
  default = "curex-final-prod"
}

variable "vm_cpus" {
  type    = number
  default = 1
}

variable "vm_memory" {
  type    = number
  default = 1048
}

variable "ovf_path" {
  type = string
  default = "C:\\Users\\ASUS TUF Gaming F15\\.vagrant.d\\boxes\\bento-VAGRANTSLASH-ubuntu-24.04\\202510.26.0\\amd64\\virtualbox\\box.ovf"
}

resource "terraform_data" "virtualbox_vm" {
  input = {
    name     = var.vm_name
    cpus     = var.vm_cpus
    memory   = var.vm_memory
    ovf_path = var.ovf_path
  }

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = <<-EOT
      $vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
      & $vbox import "${self.input.ovf_path}" --vsys 0 --vmname "${self.input.name}" --cpus ${self.input.cpus} --memory ${self.input.memory}
      & $vbox modifyvm "${self.input.name}" --paravirtprovider kvm --hpet on --nic1 nat --natpf1 "ssh,tcp,,2222,,22" --natpf1 "http,tcp,,8085,,80" --nic2 hostonly --hostonlyadapter2 "VirtualBox Host-Only Ethernet Adapter"
      & $vbox startvm "${self.input.name}" --type headless
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["PowerShell", "-Command"]
    command     = <<-EOT
      $vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
      & $vbox controlvm "${self.input.name}" poweroff 2>$null
      Start-Sleep -Seconds 3
      & $vbox unregistervm "${self.input.name}" --delete
    EOT
  }
}

output "vm_name" {
  value = terraform_data.virtualbox_vm.output.name
}
