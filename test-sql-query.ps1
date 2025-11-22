# Test SQL Query endpoint
$body = @{
    query = "SELECT * FROM customers LIMIT 5;"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:3000/api/query" -Method Post -Body $body -ContentType "application/json"

Write-Host "===== PRUEBA MODO SQL =====" -ForegroundColor Green
Write-Host ""
Write-Host "Consulta ejecutada: SELECT * FROM customers LIMIT 5;" -ForegroundColor Cyan
Write-Host ""
Write-Host "Resultado:" -ForegroundColor Yellow
Write-Host "- Success: $($response.success)" -ForegroundColor White
Write-Host "- Columnas: $($response.columns.Count)" -ForegroundColor White
Write-Host "- Filas encontradas: $($response.rowCount)" -ForegroundColor White
Write-Host ""
Write-Host "Primeros 2 registros:" -ForegroundColor Yellow
$response.rows[0..1] | ForEach-Object {
    Write-Host "  - $($_.first_name) $($_.last_name) ($($_.email))" -ForegroundColor White
}
Write-Host ""
Write-Host "Prueba SQL exitosa!" -ForegroundColor Green
