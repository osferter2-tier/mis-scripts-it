# ==============================================================================
# Script: PC_Status_Lite.ps1
# Propósito: Recopilar estado de salud del equipo sin privilegios de administrador.
# ==============================================================================

Clear-Host
Write-Host "=== REPORTE DE ESTADO DE LA PC (NIVEL: USUARIO ESTÁNDAR) ===" -ForegroundColor Cyan

# 1. DATOS DEL SISTEMA Y USUARIO
Write-Host "`n[1] DATOS GENERALES" -ForegroundColor Yellow
$Usuario = $env:USERNAME
$Equipo  = $env:COMPUTERNAME
# Usamos Get-CimInstance porque es más ligero y amigable con permisos estándar que Get-WmiObject
$OSInfo  = Get-CimInstance Win32_OperatingSystem
Write-Host "Usuario Actual : $Usuario"
Write-Host "Nombre Equipo  : $Equipo"
Write-Host "Sistema Operat.: $($OSInfo.Caption)"

# 2. TIEMPO DE ACTIVIDAD (UPTIME) - Vital para descartar "falsos reinicios" de los usuarios
$Uptime = (Get-Date) - $OSInfo.LastBootUpTime
Write-Host "Tiempo Activo  : $($Uptime.Days) días, $($Uptime.Hours) horas, $($Uptime.Minutes) minutos"

# 3. CONSUMO DE MEMORIA RAM
Write-Host "`n[2] MEMORIA RAM" -ForegroundColor Yellow
$TotalRAM = [math]::Round($OSInfo.TotalVisibleMemorySize / 1MB, 2)
$FreeRAM  = [math]::Round($OSInfo.FreePhysicalMemory / 1MB, 2)
$UsedRAM  = $TotalRAM - $FreeRAM
Write-Host "RAM Total      : $TotalRAM GB"
Write-Host "RAM Usada      : $UsedRAM GB"
Write-Host "RAM Libre      : $FreeRAM GB"

if ($FreeRAM -lt 2) {
    Write-Host "⚠️ ALERTA: La memoria RAM libre es inferior a 2 GB. Posible lentitud." -ForegroundColor Red
}

# 4. ALMACENAMIENTO (DISCO C)
Write-Host "`n[3] ALMACENAMIENTO (DISCO C:)" -ForegroundColor Yellow
$DiscoC = Get-PSDrive -Name C
$TotalC = [math]::Round(($DiscoC.Used + $DiscoC.Free) / 1GB, 2)
$LibreC = [math]::Round($DiscoC.Free / 1GB, 2)
Write-Host "Espacio Total  : $TotalC GB"
Write-Host "Espacio Libre  : $LibreC GB"

if ($LibreC -lt 15) {
    Write-Host "⚠️ ALERTA: El espacio en disco es crítico (Menor a 15 GB)." -ForegroundColor Red
}

# 5. CONECTIVIDAD Y RED
Write-Host "`n[4] RED Y CONECTIVIDAD" -ForegroundColor Yellow
# Buscamos la IP activa ignorando adaptadores virtuales o desconectados
$IP = (Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Wi-Fi","Ethernet" -ErrorAction SilentlyContinue | Select-Object -First 1).IPAddress
if (-not $IP) { $IP = "No detectada" }
Write-Host "Dirección IP   : $IP"

$PingTest = Test-NetConnection -ComputerName 8.8.8.8 -WarningAction SilentlyContinue
if ($PingTest.PingSucceeded) {
    Write-Host "Internet       : ✅ CONECTADO (Ping a DNS exitoso)" -ForegroundColor Green
} else {
    Write-Host "Internet       : ❌ DESCONECTADO (Fallo al alcanzar servidor externo)" -ForegroundColor Red
}

Write-Host "`n=== FIN DEL REPORTE ===" -ForegroundColor Cyan