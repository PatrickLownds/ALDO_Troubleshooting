# Azure Local Disconnected Operations (ALDO) Troubleshooting Portal

![Page Views](https://hits.dwyl.com/PatrickLownds/ALDO_Troubleshooting.svg)

Welcome to the diagnostics and troubleshooting repository for Azure Local Disconnected Operations. This project contains point-in-time reference guides, commands, and scripts compiled during engineering sessions.

## Available Documentation

* [**ALDO Diagnostics & Troubleshooting Guide**](./index.md) — Full technical breakdown of environment discovery, manifest inspection, log collections, Microsoft PG engineering checks, and kernel network packet tracing.
* [**Certificate Generation Delays in ALDO Build 2605**](./TroubleshootingCertificateGenerationALDOBuild2605.md) — Specific walkthrough for fixing infrastructure certificate generation blocks.
* [**Managing Secret and Certificate Rotation in Azure Local Disconnected Operations**](./articles/CertificateRotation/Managing-Secret-and-Certificate-Rotation.md) — Comprehensive guide covering lifecycle rotation triggers (post-deployment, scheduled renewals, compliance audits, and emergency compromise) along with operational procedures.
* [**Automating Air-Gapped Script Delivery via HPE iLO Virtual Media**](./articles/VirtualMedia/Automating_VirtualMedia.md) — Guide and PowerShell automation script for packaging FAT16 `.img` payloads for out-of-band virtual media deployment on Gen11 nodes.
* [**High Latency & Timeout in Connect-AzAccount**](./articles/HighLatency/HighLatency.md) — Technical breakdown of MSAL public instance discovery timeouts during disconnected authentication and step-by-step guidance for suppressing discovery via `Az.Accounts version 5.3.4`.
* [**Addressing iLO vNIC Failover Cluster Exclusion and SBE 2608 DNS Resolution Failures**](./articles/SBE/WhenDeployingSBE.md) — Technical guide on excluding HPE iLO UsbNcm vNICs from Failover Cluster networking and resolving SBE 2608 validation failures caused by inherited static DNS configurations.
* [**Azure Local Deployment Mismatch & Control Plane Desynchronisation**](./articles/ControlPlaneDesynchronisation/Control_Plane_Mismatch.md) — Technical guide on diagnosing and resolving portal/control plane desynchronisation, verifying deployment logs, and executing certificate extraction workflows for Azure Local disconnected environments.
* [**Automating Arc SDN & NSG Provisioning on Azure Local Disconnected Operations**](./articles/SDN/RunningSDNArcOnALDO.md) — Technical guide on deploying host-level SDN Network Controllers, provisioning Arc VM logical networks, and executing dual-control plane NSG security automation in air-gapped environments.
* [**Blueprint for Lifecycle Management in Air-Gapped Environments**](./articles/Update/LifecycleManagementinAirGappedEnvironments.md) - Technical guide on coordinating multi-tier update cadences, validating offline software integrity, and managing isolated release packages across air-gapped management, host fabric, and tenant workload planes.
* [**Architecting an Azure Local Disconnected Operations Proof of Concept**](./articles/PoC/ArchitectingAnALDOPoC.md) - Architectural framework for evaluating disconnected cloud capabilities, configuring low-footprint proof-of-concept topologies, and bypassing multi-node control plane constraints via custom URI parameters.

## Automation & Utility Scripts

* [**ALDO_Get-ExpiringCerts.ps1**](./articles/CertificateRotation/ALDO_Get-ExpiringCerts.ps1) — Automated PowerShell monitoring script using PSPKI auto-discovery to query AD CS and export expiring certificates to CSV.
* [**ALDO_Get-ActiveCerts.ps1**](./articles/CertificateRotation/ALDO_Get-ActiveCerts.ps1) — Interactive utility script with automated module dependencies for live AD CS certificate inspection.
* [**Mount-HPEVirtualMedia.ps1**](./Scripts/Mount-HPEVirtualMedia.ps1) — Interactive utility script using native Windows tools to build FAT16 `.img` payloads for out-of-band iLO virtual media injection.
* [**ExportedTemplate-aldosingle.zip**](./articles/PoC/ExportedTemplate-aldosingle.zip) — Infrastructure-as-Code ARM template used in POCs for automated end-to-end deployment of single-node workload clusters.
* [**Single-Server AD DS, Enterprise CA & AD FS Deployment Overview**](./articles/IdentityTrustControlPlane/DeploymentOverview.md) — Two-stage PowerShell deployment guide and automation walkthrough for standing up AD DS, Enterprise Root CA, and AD FS on a single Windows Server instance.
* [**Azure Local Disconnected Operations — TLS/SSL Certificate Diagnostic Script**](./articles/SSL-TLS/SSL-TLSDiagnosticScript.md) — Read-only PowerShell diagnostic script used to inspect the SSL/TLS certificate presented by the ALDO Management Endpoint. 
---

*Maintained by [Patrick Lownds](https://github.com/PatrickLownds) • [Contact via Email](mailto:patrick.lownds@hpe.com)*
