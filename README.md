# MikroTik Enterprise Network and Server Infrastructure

![MikroTik](https://img.shields.io/badge/MikroTik-RouterOS-red)
![Windows Server](https://img.shields.io/badge/Windows-Server-0078D4)
![Linux](https://img.shields.io/badge/Linux-Server-FCC624)
![Networking](https://img.shields.io/badge/Enterprise-Networking-green)
![HTML5](https://img.shields.io/badge/HTML5-Captive_Portal-E34F26)
![JSON](https://img.shields.io/badge/JSON-Configuration-blue)

## Project Overview

This project presents a complete enterprise network and
server infrastructure reference design based on real-world
engineering experience at Heritage Worldwide Synergy Ltd,
Nigeria.

The architecture integrates MikroTik Cloud Core routing,
enterprise switching, centralised authentication, server
infrastructure, internet access management and network
security.

The project reconstructs and modernises an infrastructure
deployment originally delivered for a government agency
in Nigeria.

## Project Objectives

- Provide reliable enterprise network connectivity.
- Implement centralised network management.
- Establish secure internet access.
- Integrate Active Directory and DNS services.
- Provide centralised mail and file transfer services.
- Implement MikroTik Hotspot authentication.
- Develop a custom captive portal access page.
- Implement bandwidth management and user profiles.
- Protect internal network and server resources.
- Document infrastructure configuration and testing.

## Network Architecture

```mermaid
flowchart TD
    ISP["Internet Service Provider"]
    CCR["MikroTik CCR Router"]
    DIST["Distribution Switch"]
    ACCESS["Access Switch"]

    AD["Active Directory and DNS"]
    MAIL["Mail Server"]
    FTP["FTP / SFTP Server"]

    PC1["Staff Workstations"]
    PC2["Administration Workstations"]
    WIFI["Corporate Wireless"]
    HOTSPOT["Hotspot Access Network"]
    PORTAL["Custom Captive Portal"]

    ISP --> CCR
    CCR -->|802.1Q Trunk| DIST

    DIST -->|VLAN 20| AD
    DIST -->|VLAN 20| MAIL
    DIST -->|VLAN 20| FTP

    DIST -->|802.1Q Trunk| ACCESS

    ACCESS -->|VLAN 10| PC1
    ACCESS -->|VLAN 50| PC2
    ACCESS -->|VLAN 30| WIFI
    ACCESS -->|VLAN 40| HOTSPOT

    HOTSPOT -.->|Authentication| PORTAL
    PORTAL -.->|RouterOS Hotspot| CCR
```

## Infrastructure Components

| Component | Function |
|---|---|
| MikroTik CCR | Enterprise routing and internet gateway |
| Distribution Switch | Network aggregation and VLAN distribution |
| Access Switch | End-user network connectivity |
| Active Directory | Centralised identity management |
| DNS Server | Internal name resolution |
| Mail Server | Enterprise email services |
| FTP / SFTP Server | Centralised file transfer |
| Hotspot Portal | Internet access authentication |
| DHCP | Automatic IP address allocation |
| Firewall | Network access control |
| Bandwidth Management | User traffic management |
| Wireless Access Points | Corporate and guest connectivity |

## VLAN and IP Addressing Plan

| VLAN | Network | Subnet | Gateway |
|---|---|---|---|
| 10 | Staff | 192.168.10.0/24 | 192.168.10.1 |
| 20 | Servers | 192.168.20.0/24 | 192.168.20.1 |
| 30 | Corporate WiFi | 192.168.30.0/24 | 192.168.30.1 |
| 40 | Hotspot | 192.168.40.0/24 | 192.168.40.1 |
| 50 | Administration | 192.168.50.0/24 | 192.168.50.1 |
| 99 | Management | 192.168.99.0/24 | 192.168.99.1 |
| 999 | Unused Native | None | None |

Inter-VLAN routing is performed by the MikroTik router.

Firewall policies will control communication between
the different network segments.

## Server Infrastructure

| Server | Hostname | IP Address |
|---|---|---|
| Active Directory and DNS | DC01 | 192.168.20.10 |
| Mail Server | MAIL01 | 192.168.20.20 |
| File Transfer Server | FILE01 | 192.168.20.30 |

Example internal domain:

corp.example.test

Staff and administration workstations will use the
Active Directory DNS server for internal name resolution.

## MikroTik Router Configuration

The proposed RouterOS configuration covers:

- WAN interface configuration
- VLAN interfaces
- Inter-VLAN routing
- Default routing
- DHCP server configuration
- DNS forwarding
- Source NAT and masquerading
- Firewall filtering
- Hotspot authentication
- User profiles
- Bandwidth management
- Network monitoring
- Optional site-to-site IPsec VPN

## Active Directory Infrastructure

```mermaid
flowchart TD
    AD["Active Directory Domain Services"]
    DNS["Internal DNS"]
    OU["Organisational Units"]
    USERS["Domain Users"]
    COMPUTERS["Domain Computers"]
    GPO["Group Policy"]
    STAFF["Staff Workstations"]
    ADMIN["Administration Workstations"]

    AD --> DNS
    AD --> OU
    OU --> USERS
    OU --> COMPUTERS
    AD --> GPO
    COMPUTERS --> STAFF
    COMPUTERS --> ADMIN
```

The proposed Windows Server environment includes:

- Active Directory Domain Services
- Internal DNS
- Organisational units
- Domain users and security groups
- Domain-joined workstations
- Group Policy management
- Password and access policies

## Hotspot and Captive Portal

The MikroTik Hotspot service provides controlled
internet access through a customised login interface.

The portal will include:

- Organisation branding
- Username and password authentication
- Responsive HTML and CSS interface
- User access profiles
- Session status
- Bandwidth limits
- Session timeout
- Logout functionality
- Optional RADIUS authentication

### Hotspot Authentication Workflow

```mermaid
flowchart TD
    USER["User Connects to Network"]
    DHCP["DHCP IP Allocation"]
    CHECK{"Authenticated?"}
    PORTAL["Captive Portal Login"]
    AUTH{"Credentials Valid?"}
    PROFILE["Apply User Profile"]
    INTERNET["Internet Access"]
    DENY["Display Login Error"]

    USER --> DHCP
    DHCP --> CHECK
    CHECK -->|Yes| INTERNET
    CHECK -->|No| PORTAL
    PORTAL --> AUTH
    AUTH -->|Yes| PROFILE
    PROFILE --> INTERNET
    AUTH -->|No| DENY
    DENY --> PORTAL
```

The public portfolio demonstration will not collect
real user credentials or impersonate a live government
authentication service.

## Proposed Bandwidth Management

| User Profile | Download | Upload | Session Limit |
|---|---|---|---|
| Administrator | 50 Mbps | 20 Mbps | 24 Hours |
| Management | 20 Mbps | 10 Mbps | 12 Hours |
| Staff | 10 Mbps | 5 Mbps | 8 Hours |
| Visitor | 3 Mbps | 1 Mbps | 2 Hours |

These values are illustrative and can be adjusted
according to available internet bandwidth.

## Network Security

The proposed security architecture includes:

- VLAN-based network segmentation
- Stateful firewall filtering
- Restricted router management access
- Guest network isolation
- Server access restrictions
- Secure authentication
- Encrypted management connections
- Secure file transfer using SFTP
- Configuration backups
- Security logging and monitoring

Unauthenticated hotspot users must not have access
to internal enterprise resources.

## Repository Structure

```text
mikrotik-enterprise-network-infrastructure/
|
|-- architecture/
|-- router/
|-- switches/
|-- servers/
|-- hotspot/
|-- automation/
|-- security/
|-- documentation/
|-- README.md
|-- LICENSE
```

## Technologies

- MikroTik RouterOS
- MikroTik Cloud Core Router
- Enterprise Ethernet Switching
- Windows Server
- Active Directory Domain Services
- Linux Server
- DHCP and DNS
- SMTP and IMAP
- FTP and SFTP
- VLAN and IEEE 802.1Q
- TCP/IP
- NAT and Firewall
- HTML5
- CSS3
- JavaScript
- JSON
- Git and GitHub

## Implementation Roadmap

- [x] Repository creation
- [x] Enterprise architecture design
- [ ] IP addressing and server inventory
- [ ] MikroTik router configuration
- [ ] Distribution switch configuration
- [ ] Access switch configuration
- [ ] DHCP and DNS configuration
- [ ] Active Directory infrastructure
- [ ] Mail server infrastructure
- [ ] File transfer server infrastructure
- [ ] Hotspot configuration
- [ ] Custom captive portal development
- [ ] User profiles and bandwidth management
- [ ] Firewall and network security
- [ ] Infrastructure integration
- [ ] Laboratory testing and validation

## Engineering Experience

This reference project draws on practical enterprise
network infrastructure deployment experience gained
through Heritage Worldwide Synergy Ltd in Nigeria.

Engineering responsibilities included network
infrastructure design, installation, configuration,
connectivity and technical project delivery.

## Project Status and Disclaimer

This repository contains reconstructed reference
configurations and proposed infrastructure enhancements.

IP addresses, hostnames, user profiles and security
policies are illustrative.

The reconstructed infrastructure has not yet been
validated in an integrated laboratory environment.

No confidential production configurations, real user
credentials or private client information are included.

Third-party branding is subject to the relevant
organisation's permission and is not covered by the
repository's open-source licence.

## Author

Rotiba Oluwafemi David

Lead Network Engineer

Heritage Worldwide Synergy Ltd

MSc Computer Science and Business Development

Ulster University, United Kingdom

[GitHub Portfolio](https://github.com/Rotiba)
integrated MikroTik enterprise network and server architecture
