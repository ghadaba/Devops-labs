$ErrorActionPreference = 'Stop'
$namespace = 'tp-ingress'

Write-Host '1. Namespace'
kubectl get namespace $namespace
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n2. Deployment and Pods"
kubectl get deployment,pods -n $namespace -o wide
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n3. Service and endpoints"
kubectl get service,endpoints -n $namespace
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n4. Ingress and controller class"
kubectl get ingress -n $namespace
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
kubectl get ingressclass nginx
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "`n5. HTTP test through the Ingress controller"
try {
    $response = Invoke-WebRequest -UseBasicParsing `
        -Uri 'http://127.0.0.1:8080/' `
        -Headers @{ Host = 'echo.lab.local' } `
        -TimeoutSec 5
    Write-Host "HTTP $([int]$response.StatusCode)"
    $response.Content
} catch {
    Write-Error 'Ingress HTTP test failed. Confirm the kubectl port-forward is running on localhost:8080.'
    throw
}
