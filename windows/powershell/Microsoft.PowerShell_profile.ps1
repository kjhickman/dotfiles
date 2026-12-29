# Aliases
Set-Alias tf terraform
Set-Alias touch New-Item
Set-Alias oc opencode

# Environment Variables
$env:CLAUDE_CODE_GIT_BASH_PATH = "C:\Program Files\Git\bin\bash.exe"
$env:OPENCODE_ENABLE_EXA = 1

# Functions
function which { Get-Command $args | Select-Object -ExpandProperty Definition }

Set-PSReadLineOption -PredictionSource HistoryAndPlugin

# PowerToys CommandNotFound module
Import-Module -Name Microsoft.WinGet.CommandNotFound

Invoke-Expression (& starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })
(&mise activate pwsh) | Out-String | Invoke-Expression
