# Aliases
Set-Alias tf terraform
Set-Alias touch New-Item
Set-Alias oc opencode

# Functions
function which { Get-Command $args | Select-Object -ExpandProperty Definition }

Set-PSReadLineOption -PredictionSource HistoryAndPlugin

# PowerToys CommandNotFound module
Import-Module -Name Microsoft.WinGet.CommandNotFound

Invoke-Expression (& starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })
(&mise activate pwsh) | Out-String | Invoke-Expression
