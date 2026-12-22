$miseExecutable = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\mise.exe'
if (Test-Path -LiteralPath $miseExecutable) {
    (& $miseExecutable activate pwsh) | Out-String | Invoke-Expression

    # cf の Node.js 要件を満たし、ほかの CLI の既定バージョンは維持する。
    function Invoke-CloudflareCli {
        & mise.exe exec node@24.22.1 -- cf.cmd @args
    }
    Set-Alias -Name cf -Value Invoke-CloudflareCli
    Set-Alias -Name cloudflare -Value Invoke-CloudflareCli
}

$onePasswordCli = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\op.exe'
if (Test-Path -LiteralPath $onePasswordCli) {
    Set-Alias -Name op -Value $onePasswordCli
}

if (Get-Command zoxide.exe -CommandType Application -ErrorAction SilentlyContinue) {
    zoxide.exe init powershell | Out-String | Invoke-Expression
}
