# Aura 8.0.1 para HY320 - instalador via ADB por Wi-Fi
#
# O que este script usa:
#   - ADB (Android Debug Bridge) na rede local, porta 5555 (depuracao por rede do projetor)
#   - Nenhum root no PC; o ADB do HY320 ja entrega shell com privilegios de root
#
# Uso:
#   powershell -ExecutionPolicy Bypass -File .\instalar-hy320.ps1 -Tv 192.168.1.50:5555
#   (sem -Tv: pergunta o IP; tambem aceita a variavel de ambiente AURA_TV)
#
# O que faz, nesta ordem:
#   1. adb connect <ip>:5555
#   2. adb install -r Aura-8.0.1-hy320.apk
#   3. cmd package set-home-activity app.aura.home/.HomeActivity
#   4. pm disable-user --user 0 com.jm.jmlauncher  (reversivel; sem isso o botao Home
#      do firmware abre o seletor "JM x Aura", pois os dois declaram HOME.JM)
#   5. permissoes e integracoes (appops / pm grant / dpm / settings / deviceidle)
#   6. protetor de tela (Ambient) + localizacao (lista de Wi-Fi) + conferencia final
param(
    [string]$Tv = $env:AURA_TV,
    [switch]$ManterJm
)

$ErrorActionPreference = 'Continue'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$apk  = Join-Path $aqui 'Aura-8.0.1-hy320.apk'
$Pkg  = 'app.aura.home'
$Jm   = 'com.jm.jmlauncher'

function Achar-Adb {
    foreach ($c in @((Join-Path $aqui 'adb.exe'), "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe")) {
        if (Test-Path $c) { return $c }
    }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

$adb = Achar-Adb
if (-not $adb) {
    Write-Host 'ADB nao encontrado. Baixe o "SDK Platform-Tools" do Android:' -ForegroundColor Red
    Write-Host '  https://developer.android.com/tools/releases/platform-tools'
    Write-Host 'e coloque o adb.exe nesta pasta (ou deixe o adb no PATH).'
    exit 1
}
if (-not (Test-Path $apk)) {
    Write-Host "APK nao encontrado nesta pasta: $apk" -ForegroundColor Red
    exit 1
}

if (-not $Tv) { $Tv = Read-Host 'IP do projetor HY320 (ex.: 192.168.1.50)' }
$Tv = "$Tv".Trim()
if ($Tv -notmatch ':\d+$') { $Tv = "${Tv}:5555" }

Write-Host ''
Write-Host '=== Aura 8.0.1 para HY320 - instalacao via ADB ===' -ForegroundColor Cyan
Write-Host "APK : $apk"
Write-Host "ADB : $adb"
Write-Host "Alvo: $Tv (ADB por Wi-Fi, porta 5555)"
Write-Host ''

# 0. Conexao ---------------------------------------------------------------
Write-Host "[0/6] Conectando por ADB (adb connect $Tv)..."
$con = ((& $adb connect $Tv 2>&1) | Out-String).Trim()
if ($con) { Write-Host "  $con" }
$estado = ''
for ($i = 0; $i -lt 15; $i++) {
    $estado = ((& $adb -s $Tv get-state 2>$null) | Out-String).Trim()
    if ($estado -eq 'device') { break }
    Start-Sleep -Seconds 1
}
if ($estado -ne 'device') {
    Write-Host "Nao foi possivel conectar em $Tv." -ForegroundColor Red
    Write-Host 'Confira: projetor ligado na mesma rede Wi-Fi do PC; Depuracao USB / por rede ligada'
    Write-Host 'em Configuracoes > Opcoes do desenvolvedor; e o IP certo em Configuracoes > Rede e Internet.'
    Write-Host 'Se o projetor mostrar "Permitir depuracao?", escolha Permitir (marque Sempre).'
    exit 1
}

function Shell([string]$cmd) { ((& $adb -s $Tv shell $cmd 2>$null) | Out-String).Trim() }

$modelo = Shell 'getprop persist.sys.model.name'
$board  = Shell 'getprop ro.product.model'
$rel    = Shell 'getprop ro.build.version.release'
$sdk    = [int](Shell 'getprop ro.build.version.sdk')
Write-Host "Conectado: $modelo ($board) - Android $rel (API $sdk)"
if ("$modelo $board" -notmatch 'HY320|t950s') {
    Write-Host 'Aviso: o aparelho nao se identifica como HY320/t950s; continuando mesmo assim.' -ForegroundColor Yellow
}
if ($sdk -lt 22) { Write-Host 'Android abaixo do minimo do Aura (5.1 / API 22).' -ForegroundColor Red; exit 1 }

# 1. Instalar --------------------------------------------------------------
Write-Host ''
Write-Host "[1/6] Instalando $([IO.Path]::GetFileName($apk)) (adb install -r)..."
$out = ((& $adb -s $Tv install -r $apk 2>&1) | Out-String)
Write-Host ("  " + ($out.Trim() -replace "`r?`n", "`n  "))
if ($out -match 'INSTALL_FAILED_UPDATE_INCOMPATIBLE') {
    Write-Host 'Ha um Aura instalado assinado com outra chave (por exemplo o APK oficial do GitHub).' -ForegroundColor Red
    Write-Host 'O Android nao deixa atualizar por cima. Para usar esta build do HY320:'
    Write-Host "  adb -s $Tv uninstall app.aura.home   (apaga os ajustes do Aura)"
    Write-Host 'e rode este instalador de novo, ou use o restore.ps1 do repo.'
    exit 1
}
if ($out -notmatch '(?m)^Success') {
    Write-Host 'A instalacao falhou; nada foi alterado.' -ForegroundColor Red
    exit 1
}

# 2. Home ------------------------------------------------------------------
Write-Host ''
Write-Host "[2/6] Definindo o Aura como tela inicial (cmd package set-home-activity)..."
$homeOut = ((& $adb -s $Tv shell cmd package set-home-activity "$Pkg/.HomeActivity" 2>&1) | Out-String).Trim()
if ($homeOut) { Write-Host "  $homeOut" }

# 3. Launcher JM (redirecionador do firmware) ------------------------------
Write-Host ''
if ($ManterJm) {
    Write-Host "[3/6] com.jm.jmlauncher mantido ativo (-ManterJm). O botao Home pode abrir um seletor." -ForegroundColor Yellow
} else {
    Write-Host "[3/6] Desativando $Jm (pm disable-user --user 0 $Jm)..."
    if ((Shell "pm list packages $Jm") -match [regex]::Escape("package:$Jm")) {
        $jmOut = ((& $adb -s $Tv shell pm disable-user --user 0 $Jm 2>&1) | Out-String).Trim()
        if ($jmOut) { Write-Host "  $jmOut" }
    } else {
        Write-Host '  nao instalado neste aparelho; nada a fazer.'
    }
}

# 4. Permissoes e integracoes ----------------------------------------------
Write-Host ''
Write-Host '[4/6] Permissoes e integracoes (appops / pm grant / dpm / deviceidle)...'
function Grant([string]$desc, [string]$cmd) {
    $r = & $adb -s $Tv shell $cmd 2>&1 | Out-String
    if ($LASTEXITCODE -eq 0) { Write-Host "  ok   $desc" } else { Write-Host "  --   $desc (nao suportado neste aparelho)" -ForegroundColor DarkYellow }
}

if ($sdk -ge 33) {
    Grant 'configuracoes restritas (Android 13+)' "appops set $Pkg ACCESS_RESTRICTED_SETTINGS allow"
    Grant 'notificacoes' 'pm grant app.aura.home android.permission.POST_NOTIFICATIONS'
}
if ($sdk -ge 31) { Grant 'Bluetooth Connect' 'pm grant app.aura.home android.permission.BLUETOOTH_CONNECT' }
if ($sdk -ge 23) {
    Grant 'Write Settings (bloqueio de anuncios / DNS)' 'appops set app.aura.home WRITE_SETTINGS allow'
    Grant 'localizacao (Wi-Fi e clima)' 'pm grant app.aura.home android.permission.ACCESS_FINE_LOCATION'
    Grant 'microfone (brilho no ritmo da musica)' 'pm grant app.aura.home android.permission.RECORD_AUDIO'
    Grant 'sobrevive ao standby (deviceidle whitelist)' "dumpsys deviceidle whitelist +$Pkg"
    Grant 'auto-start em TVs TCL/Xiaomi (opcional)' "appops set $Pkg AUTO_START allow; appops set $Pkg APP_AUTO_START allow"
}
Grant 'admin de sono (Standby / timer)' "dpm set-active-admin --user 0 $Pkg/.SleepAdmin"
Grant 'estatisticas de uso (widget Hoje)' "appops set $Pkg GET_USAGE_STATS allow"
if ($sdk -ge 24) { Grant 'compilacao AOT (desempenho)' "cmd package compile -m speed -f $Pkg" }
if ($sdk -ge 27) {
    Grant 'ouvinte de midia (Now Playing)' "cmd notification allow_listener $Pkg/$Pkg.MediaWatch"
} else {
    $cur = Shell 'settings get secure enabled_notification_listeners'
    $me = "$Pkg/$Pkg.MediaWatch"
    $list = if (-not $cur -or $cur -eq 'null') { $me } elseif ($cur.Contains($me)) { $cur } else { "${cur}:${me}" }
    Grant 'ouvinte de midia (Now Playing)' "settings put secure enabled_notification_listeners '$list'"
}
Grant 'lista Watch Next (Continue assistindo)' "pm grant $Pkg android.permission.READ_TV_LISTINGS"
Grant 'DUMP (rede Wi-Fi)' "pm grant $Pkg android.permission.DUMP"
Grant 'READ_LOGS (botao Perfil / volume segurado)' "pm grant $Pkg android.permission.READ_LOGS"
Grant 'PACKAGE_USAGE_STATS (memoria no Control Center)' "pm grant $Pkg android.permission.PACKAGE_USAGE_STATS"
Grant 'WRITE_SECURE_SETTINGS (DNS / configuracoes)' "pm grant $Pkg android.permission.WRITE_SECURE_SETTINGS"
if ($sdk -ge 26) { Grant 'instalar atualizacoes (REQUEST_INSTALL_PACKAGES)' "appops set $Pkg REQUEST_INSTALL_PACKAGES allow" }

# 5. Protetor de tela e Wi-Fi proximo --------------------------------------
Write-Host ''
Write-Host '[5/6] Protetor de tela do Aura (Ambient) e lista de Wi-Fi proximas...'
Grant 'protetor de tela = Aura Ambient' "settings put secure screensaver_components $Pkg/.Ambient"
Grant 'protetor de tela ligado' 'settings put secure screensaver_enabled 1'
Grant 'ativar ao dormir' 'settings put secure screensaver_activate_on_sleep 1'
Grant 'ativar na base/dock' 'settings put secure screensaver_activate_on_dock 1'
Grant 'localizacao ligada (lista de redes Wi-Fi)' 'cmd location set-location-enabled true'

# 6. Conferencia -----------------------------------------------------------
Write-Host ''
Write-Host '[6/6] Conferindo...'
& $adb -s $Tv shell input keyevent KEYCODE_HOME | Out-Null
Start-Sleep -Seconds 3
$ver    = Shell "dumpsys package $Pkg | grep -m1 versionName"
$homePadrao = (Shell "cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN") -split "`n" | Select-Object -Last 1
$homeJm     = (Shell "cmd package resolve-activity --brief -c android.intent.category.HOME.JM -a android.intent.action.MAIN") -split "`n" | Select-Object -Last 1
$jmOff      = ((Shell "pm list packages -d") -match [regex]::Escape("package:$Jm"))
$topo       = (Shell 'dumpsys activity activities | grep -m1 topResumedActivity') -replace '.*u0 ','' -replace ' t\d+\}$','' -replace '\}$',''

Write-Host "  versao instalada : $ver"
Write-Host "  HOME             -> $homePadrao"
Write-Host "  HOME.JM          -> $homeJm"
Write-Host "  $Jm desativado : $jmOff"
Write-Host "  em primeiro plano: $topo"
Write-Host ''
if ($homeJm -match "^$([regex]::Escape($Pkg))/" -and $homePadrao -match "^$([regex]::Escape($Pkg))/") {
    Write-Host 'Pronto: Aura 8.0.1 (HY320) instalado; Home e HOME.JM resolvem para o Aura.' -ForegroundColor Green
    Write-Host 'Teste no controle: abra outro app e aperte Home. Para desfazer, veja LEIA-ME.md.'
} else {
    Write-Host 'Aura instalado, mas o Home ainda nao resolve para ele.' -ForegroundColor Yellow
    Write-Host 'No projetor: abra o Aura > Configuracoes > Botao Home e ative; ou rode este script de novo.'
}
