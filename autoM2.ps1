# Ejecutar como Administrador
# Preparador automático de M.2

function PrepararDisco($num) {

    Set-Disk -Number $num -IsReadOnly $false -ErrorAction SilentlyContinue
    Set-Disk -Number $num -IsOffline $false -ErrorAction SilentlyContinue

    try {
        Clear-Disk -Number $num -RemoveData -RemoveOEM -Confirm:$false
    }
    catch {}

    Start-Sleep 2

    $d = Get-Disk -Number $num

    if ($d.PartitionStyle -ne "GPT") {
        Initialize-Disk -Number $num -PartitionStyle GPT
        Start-Sleep 2
    }
}

Clear-Host

$contador = 0
$ultimoID = $null

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host " PREPARADOR AUTOMATICO M.2"
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Discos procesados: 0" -ForegroundColor Green
Write-Host ""
Write-Host "CTRL + C para salir"
Write-Host ""

while ($true) {

    Update-HostStorageCache

    $disco = Get-Disk | Where-Object {
        $_.IsSystem -eq $false -and
        $_.IsBoot -eq $false -and
        $_.OperationalStatus -eq "Online"
    } | Sort-Object Number | Select-Object -First 1

    if (-not $disco) {
        $ultimoID = $null
        Start-Sleep 2
        continue
    }

    $idActual = "$($disco.FriendlyName)-$($disco.SerialNumber)-$($disco.Size)"

    if ($idActual -eq $ultimoID) {
        Start-Sleep 2
        continue
    }

    try {

        Write-Host ""
        Write-Host "Nuevo disco detectado" -ForegroundColor Yellow
        Write-Host "Nombre: $($disco.FriendlyName)"
        Write-Host "Numero: $($disco.Number)"

        PrepararDisco $disco.Number

        $contador++

        Write-Host ""
        Write-Host "M.2 PREPARADO CORRECTAMENTE" -ForegroundColor Green
        Write-Host "TOTAL PROCESADOS: $contador" -ForegroundColor Cyan
        Write-Host "Desconecta este disco y conecta el siguiente."
        Write-Host ""

        $ultimoID = $idActual
    }
    catch {

        Write-Host ""
        Write-Host "ERROR PREPARANDO DISCO" -ForegroundColor Red
        Write-Host $_.Exception.Message
        Write-Host ""

        $ultimoID = $idActual
    }

    Start-Sleep 2
}