# Test Natural Language Query endpoint
$body = @{
    query = "lista todos los clientes"
} | ConvertTo-Json

Write-Host "===== PRUEBA MODO NATURAL =====" -ForegroundColor Green
Write-Host ""
Write-Host "Pregunta: lista todos los clientes" -ForegroundColor Cyan
Write-Host ""
Write-Host "Enviando solicitud..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri "http://localhost:3000/api/natural" -Method Post -Body $body -ContentType "application/json"

    Write-Host ""
    Write-Host "Resultado:" -ForegroundColor Yellow
    Write-Host "- Success: $($response.success)" -ForegroundColor White

    if ($response.success) {
        Write-Host "- SQL Generado: $($response.generatedSQL)" -ForegroundColor Cyan
        Write-Host "- Columnas: $($response.columns.Count)" -ForegroundColor White
        Write-Host "- Filas encontradas: $($response.rowCount)" -ForegroundColor White
        Write-Host ""
        Write-Host "Primeros 3 registros:" -ForegroundColor Yellow
        $response.rows[0..2] | ForEach-Object {
            Write-Host "  - $($_.first_name) $($_.last_name) ($($_.email))" -ForegroundColor White
        }

        if ($response.debugInfo) {
            Write-Host ""
            Write-Host "Debug Info:" -ForegroundColor Magenta
            $response.debugInfo | ForEach-Object {
                $color = switch ($_.status) {
                    "success" { "Green" }
                    "error" { "Red" }
                    default { "Cyan" }
                }
                Write-Host "  [$($_.status.ToUpper())] $($_.step): $($_.message)" -ForegroundColor $color
            }
        }
    } else {
        Write-Host "- Error: $($response.error)" -ForegroundColor Red
        Write-Host "- Message: $($response.message)" -ForegroundColor Red

        if ($response.debugInfo) {
            Write-Host ""
            Write-Host "Debug Info:" -ForegroundColor Magenta
            $response.debugInfo | ForEach-Object {
                $color = switch ($_.status) {
                    "success" { "Green" }
                    "error" { "Red" }
                    default { "Cyan" }
                }
                Write-Host "  [$($_.status.ToUpper())] $($_.step): $($_.message)" -ForegroundColor $color
            }
        }
    }

    Write-Host ""
    Write-Host "Prueba Natural Language completada!" -ForegroundColor Green
} catch {
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}
