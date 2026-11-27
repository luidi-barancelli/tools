# Sobe o ambiente de teste do Checkop, cada serviço numa janela própria.
# Uso: powershell -ExecutionPolicy Bypass -File backend\tools\iniciar-tudo.ps1
$root    = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$backend = Join-Path $root 'backend'
$envFile = Join-Path $backend '.env'

$key = ((Select-String $envFile -Pattern '^\s*ZAP_API_KEY\s*=\s*(.*)$').Matches[0].Groups[1].Value).Trim().Trim('"')

function Abrir($titulo, $pasta, $comando) {
  $cmd = "`$Host.UI.RawUI.WindowTitle = '$titulo'; Set-Location -LiteralPath '$pasta'; $comando"
  Start-Process powershell -ArgumentList '-NoExit', '-Command', $cmd
}

Abrir 'ZAP :8091'    (Join-Path $backend 'tools\zap\ZAP\Zed Attack Proxy') ".\zap.bat -daemon -host 127.0.0.1 -port 8091 -config api.key=$key"
Abrir 'Motor :8010'  (Join-Path $backend 'src\py\security_engine')        'python -m uvicorn app.main:app --host 127.0.0.1 --port 8010'
Abrir 'Backend :8080' $backend                                              'npm start'
Abrir 'Front :4200'  (Join-Path $root 'front-end')                         'npx ng serve'
Abrir 'Lab :3000'    (Join-Path $backend 'tools\lab')                      'node lab-vulneravel.mjs'

Write-Host 'Abrindo 5 janelas. O ZAP leva uns 15 s; depois acesse http://localhost:4200'
