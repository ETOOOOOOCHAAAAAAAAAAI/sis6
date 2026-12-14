Write-Host "=== DESTROYING ENTIRE PROJECT INFRASTRUCTURE ===" -ForegroundColor Red
tofu destroy -auto-approve
Write-Host "=== ALL VMs AND DISKS REMOVED ===" -ForegroundColor Yellow
