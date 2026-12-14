Write-Host "=== [1/3] Provisioning VM with OpenTofu ===" -ForegroundColor Cyan
tofu init
tofu apply -auto-approve

Write-Host "=== [2/3] Waiting for SSH Daemon (127.0.0.1:2222) ===" -ForegroundColor Yellow
while (-not (Test-NetConnection -ComputerName 127.0.0.1 -Port 2222 -InformationLevel Quiet)) {
    Start-Sleep -Seconds 3
}
Start-Sleep -Seconds 15

Write-Host "=== [3/3] Running Ansible Rollout & Smoke Tests via SSH ===" -ForegroundColor Cyan
scp -o StrictHostKeyChecking=no -P 2222 -r .\ansible vagrant@127.0.0.1:/tmp/
ssh -o StrictHostKeyChecking=no -p 2222 vagrant@127.0.0.1 "sudo apt-get update -qq && sudo apt-get install -y -qq ansible && cd /tmp/ansible && sed -i 's/127.0.0.1 ansible_port=2222/127.0.0.1 ansible_connection=local/' inventory.ini && ansible-playbook playbook.yml"
