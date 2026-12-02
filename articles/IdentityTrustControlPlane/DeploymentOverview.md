# Deployment Overview: Single-Server AD DS, Enterprise CA, and AD FS Automation

This PowerShell script automates the end-to-end deployment of an identity and Public Key Infrastructure (PKI) proof-of-concept stack—**Active Directory Domain Services (AD DS)**, **Active Directory Certificate Services (Enterprise Root CA)**, and **Active Directory Federation Services (AD FS)**—onto a single Windows Server virtual machine.

[View the PowerShell deployment script](./ABCCorpPOC.ps1)

Because promoting a server to a Domain Controller requires a reboot before an Enterprise CA can be installed, the script is divided into two execution stages across seven numbered blocks:

## Stage 1: Domain Controller Promotion (Pre-Reboot)

1. **Block 1 – Configuration & Environment Variables:** Defines the core deployment parameters in memory, including the target Active Directory domain (ABCCorpALDOPOC.io), NetBIOS name (ABCCorpALDOPOC), Directory Services Restore Mode (DSRM) password, federation service display name, and AD FS endpoint FQDN (fs.ABCCorpALDOPOC.io).
2. **Block 2 – Install AD DS Feature:** Installs the AD-Domain-Services Windows Server role and its RSAT management tools. It intentionally stops short of installing AD CS at this stage because an Enterprise CA requires an active Active Directory domain to already exist.
3. **Block 3 – AD DS Forest Promotion:** Promotes the server into a new root Domain Controller for ABCCorpALDOPOC.io with integrated DNS (Install-ADDSForest) and triggers an automatic server reboot upon completion.

## Stage 2: Enterprise CA & AD FS Deployment (Post-Reboot)

4. **Block 4 – Install AD CS & AD FS Roles:** Once the administrator logs back in after the reboot, installs the ADCS-Cert-Authority and ADFS-Federation server roles along with their management tools.
5. **Block 5 – Configure Enterprise Root CA:** Initializes the server as an EnterpriseRootCA configured with a 2048-bit RSA key, SHA-256 hashing, and a 5-year root certificate validity period (Install-AdcsCertificationAuthority).
6. **Block 6 – Issue & Import AD FS SSL Certificate:** Re-initializes the domain variables, generates a certificate request .inf file for fs.ABCCorpALDOPOC.io (including the Subject Alternative Name dns=fs.ABCCorpALDOPOC.io) using the WebServer template, submits it directly to the local Enterprise CA via CertReq, imports the issued certificate into the local machine certificate store (Cert:\\LocalMachine\\My), and retrieves its thumbprint.

![Block 6 Confirmation](./AllInOne01.png)

***Figure 1:** Block 6 SSL certificate confirmation*

7. **Block 7 – AD FS Farm Deployment & Binding:** Verifies that the SSL certificate is present in Cert:\\LocalMachine\\My and deploys a new AD FS farm (Install-AdfsFarm) bound to that certificate and FQDN. Because no service account parameter is passed inline, the script pauses during this step to interactively prompt for the dedicated AD FS service account credentials (in UPN or Domain\\Username format) to complete setup.

![Block 7 Confirmation](./AllInOne02.png)

**Figure 2:** *Block 7 AD FS farm deployment and certificate binding confirmation*

## A Quick Note on the Warnings

- **Machine Restart Required:** The warning to restart is standard practice after completing core Federation Service configurations. It is recommended to perform a quick reboot of the server to ensure all AD FS Windows services and HTTP listeners initialise cleanly.
- **CertAuth / UPN Warnings:** These are expected warnings in a rapid proof-of-concept environment because the standard WebServer template certificate generated only includes the primary federation FQDN (fs.SoftBankALDOPOC.io) rather than specialised certificate-auth subdomains (certauth.) or multiple enterprise UPN suffixes. For the POC, these can be safely ignored.

You can check the health of AD FS by running **Get-AdfsProperties**

![AD FS Farm Properties Verification](./AllInOne03.png)

**Figure 3:** *AD FS farm configuration verification via `Get-AdfsProperties`*

## Key Verification Highlights

- HostName & Identifier: Correctly mapped to fs.ABCCorpALDOPOC.io and \[<http://fs.abccorpaldopoc.io/adfs/services/trust\>](<http://fs.abccorpaldopoc.io/adfs/services/trust>).
- Artifact Database: Properly bound to the local Windows Internal Database (WID) (np:\\\\.\\pipe\\microsoft##wid\\tsql\\query).
- Behaviour Level: Running at CurrentFarmBehavior : 4 (Windows Server 2016/2019/2022 standard functional level).
- Security & Response Headers: Strict Transport Security (max-age = 31536000) and modern hardening headers (X-Frame-Options: DENY) are actively provisioned.

The all-in-one AD DS, AD CS, and AD FS identity proof-of-concept environment is fully built and configured ready for any ALDO customisation.

![Ingress and Management Endpoint Certificates Extraction](./AllInOne04.png)

**Figure 4:** *Successful extraction of Ingress and Management Endpoint certificates from the CA for ALDO deployment*
