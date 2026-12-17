# vm public ip
output "public_ip_vm" {

    value = aws_instance.vm1.public_ip
  
}

# to write output of public_ip value to a file
resource "local_file" "output_file" {
  
    content = aws_instance.vm1.public_ip
   # content = "value of public_ip is ${aws_instance.vm1.public_ip}"
    #filename = "output.txt"
   filename = "${path.module}/output.txt" # this will actually make sure file will be created in the same folder from where the code is running

    
}

# vm current state
output "vm_state_info" {

    value = aws_instance.vm1.instance_state
  
}

# to show vm_name = "prem-new-vm-value" has been implemented properly
output "vm_name" {

    value = aws_instance.vm1.tags
}