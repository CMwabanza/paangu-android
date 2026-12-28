# Makes Paangu's Android signing key on this PC, then copies each value for the GitHub boxes, one at a time.
# Safe to run again: it never replaces a key that is already there.
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:USERPROFILE 'Paangu-private-key'
$pfx = Join-Path $dir 'paangu-android.pfx'
$pwFile = Join-Path $dir 'password.txt'
$fpFile = Join-Path $dir 'fingerprint.txt'

if ((Test-Path $pfx) -and (Test-Path $pwFile)) {
    Write-Host 'The key is already made. Using it.' -ForegroundColor Green
} elseif ((Test-Path $pfx) -or (Test-Path $pwFile)) {
    Write-Host "Stop: only half of the key is in $dir. Do not delete anything. Tell Claude." -ForegroundColor Red
    exit 1
} else {
    New-Item -ItemType Directory -Force $dir | Out-Null
    $chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'.ToCharArray()
    $bytes = New-Object byte[] 32
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($bytes)
    $password = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })
    $cert = New-SelfSignedCertificate -Type Custom -Subject 'CN=Paangu, O=CpTecknologys, C=KE' -KeyAlgorithm RSA -KeyLength 2048 `
        -HashAlgorithm SHA256 -KeyExportPolicy Exportable -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(40)
    $secure = ConvertTo-SecureString $password -AsPlainText -Force
    [System.IO.File]::WriteAllText($pwFile, $password)
    Export-PfxCertificate -Cert $cert -FilePath $pfx -Password $secure | Out-Null
    $hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash($cert.RawData)
    [System.IO.File]::WriteAllText($fpFile, ([System.BitConverter]::ToString($hash) -replace '-', ':'))
    Remove-Item "Cert:\CurrentUser\My\$($cert.Thumbprint)"
    Write-Host "Key made and saved in $dir" -ForegroundColor Green
}

[Convert]::ToBase64String([System.IO.File]::ReadAllBytes($pfx)) | Set-Clipboard
Write-Host ''
Write-Host 'BOX 1 is copied.' -ForegroundColor Yellow
Write-Host '  Name:   PAANGU_KEYSTORE_BASE64'
Write-Host '  Secret: click the big box and press Ctrl+V. Then click Add secret.'
Read-Host 'When it is added, press Enter here' | Out-Null

[System.IO.File]::ReadAllText($pwFile) | Set-Clipboard
Write-Host ''
Write-Host 'BOX 2 is copied.' -ForegroundColor Yellow
Write-Host '  Name:   PAANGU_KEYSTORE_PASSWORD'
Write-Host '  Secret: click the big box and press Ctrl+V. Then click Add secret.'
Read-Host 'When it is added, press Enter here' | Out-Null

Set-Clipboard -Value ' '
Write-Host ''
Write-Host 'Fingerprint (this one is public, you may paste it to Claude):' -ForegroundColor Green
Write-Host ([System.IO.File]::ReadAllText($fpFile))
Write-Host ''
Write-Host "Now copy the folder $dir to a flash disk and keep it safe." -ForegroundColor Yellow
Write-Host 'Without this key you can never update the app on phones that already have it.'
Write-Host 'KEY FINISHED'
