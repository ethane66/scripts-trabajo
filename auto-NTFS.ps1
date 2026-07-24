# Ejecutar como Administrador
# Formateo automático NTFS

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

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host " FORMATEO AUTOMATICO NTFS"
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Conecta un disco y se formateara automaticamente."
Write-Host "Desconectalo y conecta el siguiente."
Write-Host ""
Write-Host "CTRL+C para salir"
Write-Host ""

$ultimoID = $null
$contadorDiscos = 0

while ($true) {

    Update-HostStorageCache

    $disco = Get-Disk | Where-Object {
        $_.IsSystem -eq $false -and
        $_.IsBoot -eq $false -and
        $_.OperationalStatus -eq "Online"
    } | Sort-Object Number | Select-Object -First 1

    if (-not $disco) {

        # No hay disco conectado
        $ultimoID = $null
        Start-Sleep 2
        continue
    }

    $idActual = "$($disco.FriendlyName)-$($disco.SerialNumber)-$($disco.Size)"

    # Ya procesado
    if ($idActual -eq $ultimoID) {
        Start-Sleep 2
        continue
    }

    $num = $disco.Number

    Write-Host ""
    Write-Host "=====================================" -ForegroundColor DarkCyan
    Write-Host "Nuevo disco detectado" -ForegroundColor Yellow
    Write-Host "Disco: $($disco.FriendlyName)"
    Write-Host "Numero: $num"
    Write-Host "Total procesados: $contadorDiscos" -ForegroundColor Cyan
    Write-Host "=====================================" -ForegroundColor DarkCyan
    Write-Host ""

    try {

        PrepararDisco $num

        Get-Partition -DiskNumber $num -ErrorAction SilentlyContinue |
            Remove-Partition -Confirm:$false -ErrorAction SilentlyContinue

        Start-Sleep 2

        $part = New-Partition `
            -DiskNumber $num `
            -UseMaximumSize `
            -AssignDriveLetter

        Start-Sleep 2

        Format-Volume `
            -Partition $part `
            -FileSystem NTFS `
            -NewFileSystemLabel "DATOS" `
            -Force

        $contadorDiscos++

        Write-Host ""
        Write-Host "DISCO FORMATEADO CORRECTAMENTE" -ForegroundColor Green
        Write-Host "TOTAL DE DISCOS FORMATEADOS: $contadorDiscos" -ForegroundColor Green
        Write-Host "Desconecta este disco y conecta el siguiente."
        Write-Host ""

        $ultimoID = $idActual
    }
    catch {

        Write-Host ""
        Write-Host "ERROR FORMATEANDO DISCO" -ForegroundColor Red
        Write-Host $_.Exception.Message
        Write-Host ""

        $ultimoID = $idActual
    }

    Start-Sleep 2
}