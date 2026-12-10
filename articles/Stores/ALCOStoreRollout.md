# Azure Local Connected Operations (ALCO) End-to-End Store Rollout Workflow

Deploying edge infrastructure across distributed retail locations requires a repeatable, low-touch delivery model that minimises on-site engineering time while maintaining strict configuration consistency. This end-to-end workflow outlines the standard six-stage rollout lifecycle for Azure Local Connected Operations (ALCO), from factory pre-staging and physical installation by a Customer Engineer (CE) through to remote cloud-driven cluster provisioning, AKS Arc workload enablement, and ongoing lifecycle operations.

**1\. Factory & Pre-Shipment Staging (Order -> Factory Build)**

- **Order & Build Specification:** Order the platform as a Premier Solution with the target Azure Stack HCI OS image and matching Solution Builder Extension (SBE) package pre-installed/staged at the factory (note: the factory image may not be latest release).
- **Pre-Staging / iLO & Identity Prep:** Whether completed in factory integration (including HPE Factory Express) or partner staging, lock down out-of-band management (iLO/BMC IP and access, firmware baseline alignment) pre-stage updated operating system or SBE updates to avoid large downloads over low-bandwidth store links, and capture hardware identifiers (serials/MACs/iLO IPs) so remote engineers know what is landing in each store.
- **Ship to Store:** Hardware arrives on-site ready for physical installation without needing an on-site OS image/SBE build step.

&nbsp;**2\. In-Store Physical Install by CE (Rack, Power & Network)**

- **Rack & Cable:** The CE racks the server(s), connects power (dual feeds where applicable), wires management/BMC and data/storage/compute uplinks to store Top-of-Rack (ToR) switches, as per agreed network topology, and labels ports cleanly.
- **Smoke Check & Handoff:** The CE verifies power-on, BMC/iLO reachability, and link-up on required interfaces, then **hands off to the remote deployment team, leaving no complex cluster/OS installation left on the CE in the store.**

&nbsp;**3\. Store Network & Pre-Deployment Readiness (Store -> Azure Control Plane)**

- **Network & Firewall Path:** Confirm store outbound connectivity (or proxy/Arc Gateway path) to required Azure and Arc endpoints, along with internal DNS, identity (**AD DS vs. Local Identity**), and Azure Key Vault prerequisites.
- **Pre-Checks & Policy Alignment:** Validate baseline hardware, firmware, and network readiness, and apply required Azure Policy / configuration baselines prior to Arc onboarding and cluster creation.

&nbsp;**4\. Remote Deployment (Cloud-Driven or ARM Template)**

Once network readiness and pre-checks are verified, a remote operator drives Arc onboarding and Azure Local instance deployment from outside the store:

- **Azure Arc Enrollment (First Step):** Register the node(s) with Azure Arc and confirm required Azure Local extensions and resource providers are healthy so the machine(s) appear ready in Azure.
- **Cloud-Driven (Portal / CLI / PowerShell):** Ideal for pilot stores, single-site rollouts, or interactive validation, walks through networking intents, storage, identity/Key Vault, and cluster creation.
- **ARM Template Driven:** Ideal for repeatable multi-store rollouts, parameterises store-specific values (instance name, IP pools/VLANs, node list, tags, Key Vault/witness details) while keeping cluster topology consistent across stores.

&nbsp;**5\. Post-Deployment Operations**

- **Operational Steady State:** Cluster, Storage Spaces Direct (S2D), Hyper-V, and Arc Resource Bridge (ARB, where used) are live and managed remotely.
- **Lifecycle & Updates:** Ongoing SBE updates, firmware/driver alignment, and Azure Local platform updates are orchestrated through Azure and supported update workflows within approved maintenance windows.

&nbsp;**6\. AKS Arc Deployment (Workload Clusters & Platform Stack)**

Once the Azure Local cluster and Arc Resource Bridge (ARB) are live, deploy and standardise AKS Arc clusters remotely:

- **Cluster Provisioning (Portal / CLI or ARM):** Stand up the AKS Arc cluster(s) on the Azure Local instance using repeatable templates or automation, defining control-plane/worker node pools, VM sizes, Kubernetes version, and virtual network/IP assignments.
- **Networking, Storage & Identity:** Wire AKS Arc into store/cluster networking (logical networks / load balancer VIPs), storage classes backed by S2D, and cluster/workload identity or RBAC policies.
- **Workload & Extension Onboarding:** Deploy baseline add-ons/extensions (such as monitoring, GitOps/Flux, ingress/service mesh, or disconnected/local AI/inference components) and validate workload readiness.

![Azure Local - Factory to Store Deployment Framework](/articles/SSL-TLS/ALCOStoresWorkflow.png) 

## ALCO Store Rollout Governance: Roles & Responsibilities (RACI)

Below is a concise RACI matrix mapping responsibilities across the six ALCO store rollout stages:

| Rollout Stage & Key Deliverable                                                                                         | Factory Express / Staging | On-Site CE    | Store Network / Infra Team | Remote Cloud / Deployment Eng | Retail Ops / Service Owner |
| ----------------------------------------------------------------------------------------------------------------------- | ------------------------- | ------------- | -------------------------- | ----------------------------- | -------------------------- |
| **1\. Factory & Pre-Shipment Staging**<br><br>_(Premier build, OS/SBE update, iLO/firmware baseline, asset capture)_    | R/A                       | I             | C                          | C                             | I                          |
| **2\. In-Store Physical Install**<br><br>_(Rack, dual power, ToR cabling, port labelling, BMC/link smoke check)_        | I                         | R             | C                          | A (Handoff)                   | I                          |
| **3\. Store Network & Pre-Checks**<br><br>_(Outbound firewall/Arc Gateway, DNS, AD/Key Vault, policy baselines)_        | N/A                       | I             | R                          | A                             | I                          |
| **4\. Remote Azure Local Deployment**<br><br>_(Arc onboarding, networking intents, S2D & cluster creation via CLI/ARM)_ | N/A                       | N/A           | C                          | R/A                           | I                          |
| **5\. Post-Deployment Operations**<br><br>_(Steady-state cluster/ARB ops, scheduled SBE & platform updates)_            | N/A                       | I (Break-fix) | C                          | R                             | A                          |
| **6\. AKS Arc & Workload Onboarding**<br><br>_(Workload cluster provisioning, VIPs/storage, GitOps/AI extensions)_      | N/A                       | N/A           | C                          | R/A                           | C                          |

## Key Handoff Gates

To prevent stalls between on-site and remote teams, progression across the rollout lifecycle is governed by formal handoff gates. Each gate defines the minimum verification criteria and artefacts required before responsibility transfers to the next team, ensuring issues are caught early and no on-site Customer Engineer (CE) is left waiting on remote prerequisites.

- **Stage 1 → Stage 2:** Factory/Staging delivers the hardware manifest (serial numbers, MAC addresses, iLO IPs, and staged OS/SBE version) to the Remote Deployment team before site arrival.
- **Stage 2 → Stage 3/4:** The On-Site CE completes the physical smoke check and confirms iLO/BMC reachability before leaving the store, shifting all remaining tasks to remote execution.
- **Stage 4 → Stage 5/6:** Remote Deployment Engineers validate cluster health and Arc Resource Bridge (ARB) status prior to AKS Arc provisioning and transition into steady-state maintenance windows.

## Pre-Deployment Readiness Checklist (Gate to Stage 4)

Standardised, repeatable remote deployment relies on validating store-level dependencies before automation runs. The checklist below defines the mandatory readiness criteria across hardware handoff, store networking, identity, and Azure governance that must be confirmed prior to triggering Stage 4 cluster provisioning.

**1\. Hardware & Factory Handoff (From Stage 1 & Stage 2)**

- **Asset Manifest Verified:** Serial numbers, node hostnames, NIC MAC addresses, and assigned iLO/BMC IP addresses logged in the store deployment parameter file.
- **Firmware & Base Image Confirmed:** Staged Azure Stack HCI OS build and Solution Builder Extension (SBE) version verified against the target store baseline (including any Factory Express pre-staged updates for low-bandwidth sites).
- **Out-of-Band Access Tested:** Remote iLO/BMC HTTPS and virtual console reachability confirmed over the store management network, with factory default credentials rotated.
- **Physical Link-Up Confirmed:** On-site CE handoff complete; management, compute, and storage ToR switch ports show active link-up and match the store VLAN/topology design.

**2\. Store Network & Firewall Readiness (From Stage 3)**

- **Outbound Azure & Arc Endpoints:** Firewall rules or proxy/Azure Arc Gateway paths verified from the store management subnet to required Azure Resource Manager, Azure Arc, Microsoft Entra ID, and download/update endpoints.
- **Internal Network & IPAM:** Management, storage (SMB/RDMA where applicable), compute, and AKS Arc logical network VLANs, subnets, gateways, and static IP pools reserved and non-overlapping.
- **DNS & NTP Resolution:** Forward and reverse DNS records created for cluster nodes, cluster name/IP, and infrastructure endpoints; reliable NTP time synchronisation reachable from all nodes.

**3\. Identity, Security & Azure Prerequisites**

- **Identity Provider Ready:** Active Directory Domain Services (AD DS) Organisational Unit (OU), deployment service account permissions, and DNS dynamic update rights prepared—or Local Identity prerequisites validated if deploying without AD DS.
- **Azure Target Environment:** Target Azure subscription, resource group, Azure region, custom location, and RBAC role assignments (Azure Stack HCI Administrator, Reader, Key Vault Secrets Officer as required) provisioned.
- **Key Vault & Storage:** Azure Key Vault created (with purge protection and soft-delete enabled) for BitLocker/recovery keys and deployment secrets, plus cloud witness storage account (or local witness share) configured.
- **Azure Policy & Governance:** Baseline Azure Policy definitions, diagnostic/monitoring workspaces, and resource tagging standards assigned to the store resource group.

**4\. Deployment Automation & Rollback Readiness**

- **ARM / Bicep Parameter File Validated:** Store-specific JSON parameter file populated (instance name, node list, IP pools, VLAN IDs, Key Vault URI, witness details) and validated with what-if or schema checks.
- **Support & Escalation Contacts:** Store site contact, local network engineer, and CE break-fix escalation path confirmed for the scheduled remote deployment window.
