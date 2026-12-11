# Azure Local Disconnected Operations — TLS/SSL Certificate Diagnostic Script

A read-only PowerShell diagnostic tool used to inspect the SSL/TLS certificate presented by an Azure Local Disconnected Operations (ALDO) endpoint and verify whether the local Windows machine trusts its certificate chain.

**Overview**

When PowerShell or .NET-based commands (such as Get-AldoExpansionPackUploadStatus or Start-AldoExpansionPackInstallation) fail with Could not create SSL/TLS secure channel, this script isolates the TLS handshake to inspect the server certificate without modifying any system configuration or sending application payloads.

[View the SSL/TLS Diagnostic Script](./SSL-TLSDiagnosticScript.ps1)

**What the Script Does**

1. **Opens a TCP & TLS Socket:** Connects to the target IP and port (172.11.11.25:9443) using TcpClient and SslStream.
2. **Bypasses Initial Validation for Inspection:** Temporarily accepts the remote certificate during the handshake so the certificate can still be retrieved and examined even if Windows does not trust it.
3. **Extracts Certificate Metadata:** Outputs the certificate's Subject, Issuer, Thumbprint, validity dates (NotBefore / NotAfter), and Subject Alternative Name (SAN) entries.
4. **Verifies Local Chain Trust:** Evaluates the certificate chain against the local Windows trust store (X509Chain) with online revocation checking disabled (RevocationMode = NoCheck) for disconnected/air-gapped environments.
5. **Cleans Up Resources:** Disposes of the SslStream and TcpClient connections cleanly in a finally block.

**Usage**

1. Open PowerShell on the management host running the AzureLocalDisconnectedOperations module.
2. Update \$TargetIP and \$Port if your appliance ingress uses a different IP address or port.
3. Run the script and review the output.

#### Figure 1: Output from SSL/TLS Script
![SSL/TLS Diagnostic Script Output](/articles/SSL-TLS/SSL-TLSDiagnosticScript.png) 

**Interpreting the Output**

| **Output / Status**                         | **Meaning & Next Step**                                                                                                                                                                         |
| ------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Chain Trusted by Windows: True**          | The server certificate chain is valid and trusted by Windows. If .NET HTTPS calls still fail, check mutual TLS (mTLS) client certificate permissions or SAN IP/DNS matching.                    |
| **UntrustedRoot / PartialChain**            | The issuing Root CA or Intermediate CA certificate is missing from Cert:\\LocalMachine\\Root or Cert:\\LocalMachine\\CA. Import the issuing CA certificates into the local machine store.       |
| **NotTimeValid**                            | The server certificate has expired or is not yet valid, or the host system clock is out of sync.                                                                                                |
| **SAN Mismatch (DNS Name= vs IP Address=)** | Connecting via raw IP when the SAN only contains a DNS Name entry can cause strict .NET hostname validation to fail. Ensure the SAN includes the IP address or connect using the matching FQDN. |
