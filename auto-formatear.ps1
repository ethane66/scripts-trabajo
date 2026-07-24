# Ejecutar como administrador
# CREADO POR ETHAN

function __chk {
    try {
        $k = -join (69,84,72,65,78 | ForEach-Object {[char]$_})
        $t = [System.IO.File]::ReadAllText($PSCommandPath)

        if ($t -notmatch $k) {
            throw ""
        }
    }
    catch {
        Write-Host "Error de validacion ETHAN" -ForegroundColor Red
        Pause
        exit
    }
}

function PrepararDisco($num) {

    __chk

    Set-Disk -Number $num -IsReadOnly $false -ErrorAction SilentlyContinue
    Set-Disk -Number $num -IsOffline $false -ErrorAction SilentlyContinue

    try {
        Clear-Disk -Number $num -RemoveData -RemoveOEM -Confirm:$false
    } catch {}

    Start-Sleep 2

    $d = Get-Disk -Number $num

    if ($d.PartitionStyle -ne "GPT") {
        Initialize-Disk -Number $num -PartitionStyle GPT
        Start-Sleep 2
    }
}

function AutoModo {

    __chk

    Write-Host "====================================="
    Write-Host "GESTOR AUTOMATICO DE DISCOS"
    Write-Host "CREADO POR ETHAN"
    Write-Host "====================================="
    Write-Host ""
    Write-Host "Esperando discos... (Ctrl + C para salir)" -ForegroundColor Yellow

    $ultimoID = ""

    while ($true) {

        Update-HostStorageCache

        $disco = Get-Disk | Where-Object {
            $_.IsSystem -eq $false -and
            $_.IsBoot -eq $false -and
            $_.OperationalStatus -eq "Online"
        } | Select-Object -First 1

        if (-not $disco) {
            Start-Sleep 2
            continue
        }

        $id = "$($disco.FriendlyName)-$($disco.Size)"

        if ($id -eq $ultimoID) {
            Start-Sleep 2
            continue
        }

        $num = $disco.Number
        $disco = Get-Disk -Number $num

        $ultimoID = "$($disco.FriendlyName)-$($disco.Size)"

        Write-Host ""
        Write-Host "Nuevo disco detectado" -ForegroundColor Cyan
        Write-Host "Nombre: $($disco.FriendlyName)"
        Write-Host "Tipo: $($disco.BusType)"

        # ✅ DETECCION POR ADAPTADOR
        if ($disco.FriendlyName -match "Realtek") {

            Write-Host "M.2 detectado (Realtek) -> preparando..." -ForegroundColor Yellow

            PrepararDisco $num

            Write-Host "M.2 listo (sin formato)" -ForegroundColor Green
        }
        else {

            Write-Host "HDD detectado (USB) -> FORMATEANDO..." -ForegroundColor Yellow

            PrepararDisco $num

            Get-Partition -DiskNumber $num -ErrorAction SilentlyContinue |
                Remove-Partition -Confirm:$false -ErrorAction SilentlyContinue

            Start-Sleep 2

            $part = New-Partition -DiskNumber $num -UseMaximumSize -AssignDriveLetter

            Start-Sleep 2

            Format-Volume -Partition $part -FileSystem NTFS -NewFileSystemLabel "DATOS" -Force

            Write-Host "DISCO FORMATEADO OK" -ForegroundColor Green
        }

        Write-Host "----- Esperando siguiente disco -----" -ForegroundColor DarkGray

        Start-Sleep 3
    }
}

AutoModo