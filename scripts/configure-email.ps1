$ErrorActionPreference = 'Stop'
$sender = 'innovaconcre@gmail.com'
$username = ([string]$env:EMAIL_USERNAME).Trim()
$password = ($env:EMAIL_PASSWORD -replace '\s', '')
if ($username -ine $sender -or [string]::IsNullOrWhiteSpace($password)) {
    throw 'Set EMAIL_USERNAME to the project Gmail address and EMAIL_PASSWORD to its Google app password in the demo environment.'
}
if ([string]::IsNullOrWhiteSpace($env:API_APP_NAME) -or [string]::IsNullOrWhiteSpace($env:RESOURCE_GROUP)) {
    throw 'Azure application and resource group variables are required.'
}
$settings = @{
    EmailSettings__Host = 'smtp.gmail.com'
    EmailSettings__Port = '587'
    EmailSettings__UseSsl = 'false'
    EmailSettings__SenderEmail = $sender
    EmailSettings__SenderName = 'Concre Innova'
    EmailSettings__Username = $username
    EmailSettings__Password = $password
}
$temporaryDirectory = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [IO.Path]::GetTempPath() }
$path = Join-Path $temporaryDirectory ('email-settings-' + [guid]::NewGuid().ToString('N') + '.json')
try {
    [IO.File]::WriteAllText($path, ($settings | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
    & az webapp config appsettings set --name $env:API_APP_NAME --resource-group $env:RESOURCE_GROUP --settings "@$path" --output none --only-show-errors
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply Gmail configuration to Azure.' }
    # Read back only non-secret values. Credentials never leave environment/temporary file.
    $actualHost = & az webapp config appsettings list --name $env:API_APP_NAME --resource-group $env:RESOURCE_GROUP --query "[?name=='EmailSettings__Host'].value | [0]" --output tsv --only-show-errors
    if ($LASTEXITCODE -ne 0 -or $actualHost.Trim() -cne 'smtp.gmail.com') { throw 'Azure SMTP host verification failed.' }
    Write-Output 'GMAIL_SMTP_CONFIGURED'
} finally {
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
    $password = $null
    $settings = $null
}
