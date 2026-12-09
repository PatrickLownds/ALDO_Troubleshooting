<#
.SYNOPSIS
    Retrieves and validates the SSL/TLS server certificate and Windows trust chain
    for an Azure Local Disconnected Operations endpoint.

.DESCRIPTION
    This read-only diagnostic script opens a raw TCP connection to the specified
    target IP and port, performs a TLS handshake using SslStream while bypassing
    initial certificate rejection so the remote certificate can be inspected,
    outputs key certificate metadata and Subject Alternative Name (SAN) entries,
    and evaluates the certificate chain against the local Windows certificate store
    with revocation checks disabled for disconnected/air-gapped environments.

.NOTES
    Target    : 172.11.11.25 (default port 9443)
    Behavior  : Read-only diagnostic; makes no configuration changes and sends no application payload.

.PREREQUISITES
    - Run from a Windows host with network connectivity to $TargetIP:$Port.
    - Appropriate root/intermediate CA certificates installed in the local Windows trust store
      if chain validation is expected to return True.

.EXAMPLE
    .\Test-AldoEndpointTls.ps1
    Connects to 172.11.11.25 on TCP port 9443, prints the server certificate details
    and SAN entries, and checks whether Windows trusts the certificate chain.
#>

$TargetIP = "172.11.11.25"
$Port = 9443   # <-- Replace with the open port from Step 1

$tcp = $null
$ssl = $null
try {
    $tcp = [System.Net.Sockets.TcpClient]::new($TargetIP, $Port)
    $callback = [System.Net.Security.RemoteCertificateValidationCallback]{ $true }
    $ssl = [System.Net.Security.SslStream]::new($tcp.GetStream(), $false, $callback)
    $ssl.AuthenticateAsClient($TargetIP)

    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]$ssl.RemoteCertificate
    $cert | Format-List Subject, Issuer, Thumbprint, NotBefore, NotAfter
    $cert.Extensions | Where-Object { $_.Oid.FriendlyName -like "*Subject Alternative Name*" } | ForEach-Object { $_.Format($true) }

    $chain = New-Object System.Security.Cryptography.X509Certificates.X509Chain
    $chain.ChainPolicy.RevocationMode = [System.Security.Cryptography.X509Certificates.X509RevocationMode]::NoCheck
    $isValid = $chain.Build($cert)

    Write-Host "`nChain Trusted by Windows: $isValid" -ForegroundColor Cyan
    $chain.ChainStatus | Format-Table Status, StatusInformation
}
finally {
    if ($ssl) { $ssl.Dispose() }
    if ($tcp) { $tcp.Dispose() }
}