# Ejecutar como administrador

# 🔹 VALIDACION DEL FUNCIONAMIENTO V2.1
function __chk {
    try {
        $k = -join (69,84,72,65,78 | ForEach-Object {[char]$_})  

        $f = $PSCommandPath
        if (-not $f) { throw "" }

        $t = [IO.File]::ReadAllText($f)

        
        if ($t.IndexOf("CREADO POR $k") -lt 0) {
            throw ""
        }
    }
    catch {
        Write-Host "Error: parece que alguien ha querido llevarse el trabajo de ETHAN" -ForegroundColor Red
        exit
    }
}

function MostrarMenu {

    Clear-Host
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host "           GESTOR DE DISCOS          " -ForegroundColor White
    Write-Host "           CREADO POR ETHAN          " -ForegroundColor White
    Write-Host "=====================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "1 - M.2 (Limpiar + Inicializar SIN formato)"
    Write-Host "2 - Formatear NTFS"
    Write-Host "Q - Salir"
    Write-Host ""
}

function ObtenerDisco {

    Update-HostStorageCache

    $discos = Get-Disk | Where-Object {
        $_.IsSystem -eq $false -and
        $_.IsBoot -eq $false -and
        $_.OperationalStatus -eq "Online"
    }

    if ($discos.Count -eq 0) {
        Write-Host "No se detecta ningun disco" -ForegroundColor Red
        return $null
    }

    return $discos[0].Number
}

function PrepararDisco($num) {  

    Set-Disk -Number $num -IsReadOnly $false -ErrorAction SilentlyContinue
    Set-Disk -Number $num -IsOffline $false -ErrorAction SilentlyContinue

    try {
        Clear-Disk -Number $num -RemoveData -RemoveOEM -Confirm:$false
    } catch {}

    Start-Sleep 2

    $disco = Get-Disk -Number $num

    if ($disco.PartitionStyle -ne "GPT") {
        Initialize-Disk -Number $num -PartitionStyle GPT
        Start-Sleep 2
    }

    Set-Disk -Number $num -IsOffline $false
}

# Bucle principal
while ($true) {

    MostrarMenu
    $op = Read-Host "Selecciona una opcion"

    if ($op -eq "1") {

        Write-Host ""
        Write-Host "Buscando disco..." -ForegroundColor Yellow

        $num = ObtenerDisco
        if ($num -eq $null) { Pause; continue }

        Write-Host "Procesando disco $num (M.2)..."

        PrepararDisco $num

        Write-Host "Disco listo (sin formato, no asignado)" -ForegroundColor Green

        Pause
    }

    elseif ($op -eq "2") {

        Write-Host ""
        Write-Host "Buscando disco..." -ForegroundColor Yellow

        $num = ObtenerDisco
        if ($num -eq $null) { Pause; continue }

        Write-Host "Procesando disco $num (NTFS)..."

        PrepararDisco $num

        Write-Host "Creando particion..."
        $part = New-Partition -DiskNumber $num -UseMaximumSize -AssignDriveLetter

        Start-Sleep 2

        if (-not $part.DriveLetter) {

            Write-Host "Asignando letra..."

            $letra = (65..90 | ForEach-Object {[char]$_} | Where-Object {
                -not (Get-PSDrive -Name $_ -ErrorAction SilentlyContinue)
            } | Select-Object -First 1)

            Add-PartitionAccessPath -DiskNumber $num -PartitionNumber $part.PartitionNumber -DriveLetter $letra

            $part = Get-Partition -DiskNumber $num -PartitionNumber $part.PartitionNumber
        }

        Write-Host "Formateando en NTFS..."
        Format-Volume -Partition $part -FileSystem NTFS -NewFileSystemLabel "DATOS" -Force -Confirm:$false

        Write-Host "Disco formateado correctamente" -ForegroundColor Green

        Pause
    }

    elseif ($op -eq "q" -or $op -eq "Q") {
        break
    }
}