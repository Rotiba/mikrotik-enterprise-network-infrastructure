# ==================================================
# MIKROTIK ENTERPRISE NETWORK INFRASTRUCTURE
# Heritage Worldwide Synergy Ltd
# Author: Rotiba Oluwafemi David
# Platform: MikroTik RouterOS v7
# Configuration: Reconstructed Reference Design
# Intended for an isolated laboratory environment
# ==================================================

# 1. SYSTEM IDENTITY

/system identity
set name=ENTERPRISE-CCR-01

# 2. PHYSICAL INTERFACES

/interface ethernet
set [find default-name=ether1] comment="ISP WAN"
set [find default-name=ether2] comment="Distribution Switch Trunk"

# 3. VLAN INTERFACES

/interface vlan
add name=vlan10-staff interface=ether2 vlan-id=10
add name=vlan20-servers interface=ether2 vlan-id=20
add name=vlan30-wifi interface=ether2 vlan-id=30
add name=vlan40-hotspot interface=ether2 vlan-id=40
add name=vlan50-admin interface=ether2 vlan-id=50
add name=vlan99-management interface=ether2 vlan-id=99

# 4. INTERFACE LISTS

/interface list
add name=ENTERPRISE-WAN
add name=ENTERPRISE-LAN

/interface list member
add interface=ether1 list=ENTERPRISE-WAN
add interface=vlan10-staff list=ENTERPRISE-LAN
add interface=vlan20-servers list=ENTERPRISE-LAN
add interface=vlan30-wifi list=ENTERPRISE-LAN
add interface=vlan40-hotspot list=ENTERPRISE-LAN
add interface=vlan50-admin list=ENTERPRISE-LAN
add interface=vlan99-management list=ENTERPRISE-LAN

# 5. WAN CONFIGURATION
# Assumes ISP provides addressing through DHCP

/ip dhcp-client
add interface=ether1 add-default-route=yes use-peer-dns=no disabled=no

# 6. INTERNAL IP ADDRESSING

/ip address
add address=192.168.10.1/24 interface=vlan10-staff
add address=192.168.20.1/24 interface=vlan20-servers
add address=192.168.30.1/24 interface=vlan30-wifi
add address=192.168.40.1/24 interface=vlan40-hotspot
add address=192.168.50.1/24 interface=vlan50-admin
add address=192.168.99.1/24 interface=vlan99-management

# 7. DHCP ADDRESS POOLS

/ip pool
add name=pool-staff ranges=192.168.10.50-192.168.10.250
add name=pool-wifi ranges=192.168.30.50-192.168.30.250
add name=pool-hotspot ranges=192.168.40.50-192.168.40.250
add name=pool-admin ranges=192.168.50.50-192.168.50.250

# 8. DHCP SERVERS

/ip dhcp-server
add name=dhcp-staff interface=vlan10-staff address-pool=pool-staff lease-time=8h disabled=no
add name=dhcp-wifi interface=vlan30-wifi address-pool=pool-wifi lease-time=8h disabled=no
add name=dhcp-hotspot interface=vlan40-hotspot address-pool=pool-hotspot lease-time=2h disabled=no
add name=dhcp-admin interface=vlan50-admin address-pool=pool-admin lease-time=8h disabled=no

# 9. DHCP NETWORK SETTINGS

/ip dhcp-server network
add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.20.10 domain=corp.example.test
add address=192.168.30.0/24 gateway=192.168.30.1 dns-server=192.168.20.10 domain=corp.example.test
add address=192.168.40.0/24 gateway=192.168.40.1 dns-server=192.168.40.1
add address=192.168.50.0/24 gateway=192.168.50.1 dns-server=192.168.20.10 domain=corp.example.test

# 10. ROUTER DNS FORWARDING

/ip dns
set servers=1.1.1.1,8.8.8.8 allow-remote-requests=yes

# 11. INTERNAL NETWORK ADDRESS LIST

/ip firewall address-list
add list=INTERNAL-NETWORKS address=192.168.10.0/24
add list=INTERNAL-NETWORKS address=192.168.20.0/24
add list=INTERNAL-NETWORKS address=192.168.30.0/24
add list=INTERNAL-NETWORKS address=192.168.40.0/24
add list=INTERNAL-NETWORKS address=192.168.50.0/24
add list=INTERNAL-NETWORKS address=192.168.99.0/24

# 12. BASELINE ROUTER INPUT PROTECTION

/ip firewall filter
add chain=input action=accept connection-state=established,related comment="Established connections"
add chain=input action=drop connection-state=invalid comment="Drop invalid connections"
add chain=input action=accept in-interface=ether1 protocol=udp src-port=67 dst-port=68 comment="WAN DHCP"
add chain=input action=accept in-interface-list=ENTERPRISE-LAN protocol=udp dst-port=67 comment="Internal DHCP"
add chain=input action=accept in-interface=vlan99-management src-address=192.168.99.0/24 comment="Management access"
add chain=input action=accept in-interface=vlan40-hotspot protocol=udp dst-port=53 comment="Hotspot DNS UDP"
add chain=input action=accept in-interface=vlan40-hotspot protocol=tcp dst-port=53 comment="Hotspot DNS TCP"
add chain=input action=accept in-interface-list=ENTERPRISE-LAN protocol=icmp comment="Internal diagnostics"
add chain=input action=drop comment="Default deny router access"

# 13. BASELINE FORWARDING POLICIES
# Hotspot internet access remains blocked until
# captive portal authentication is configured.

/ip firewall filter
add chain=forward action=drop connection-state=invalid
add chain=forward action=drop in-interface=vlan40-hotspot dst-address-list=INTERNAL-NETWORKS comment="Isolate hotspot users"
add chain=forward action=drop in-interface=vlan40-hotspot comment="Block hotspot pending authentication"
add chain=forward action=accept connection-state=established,related
add chain=forward action=accept in-interface=vlan99-management src-address=192.168.99.0/24 dst-address-list=INTERNAL-NETWORKS comment="Network management"
add chain=forward action=accept in-interface=vlan10-staff dst-address=192.168.20.10 protocol=udp dst-port=53 comment="Staff DNS"
add chain=forward action=accept in-interface=vlan10-staff dst-address=192.168.20.10 protocol=tcp dst-port=53
add chain=forward action=accept in-interface=vlan30-wifi dst-address=192.168.20.10 protocol=udp dst-port=53 comment="Corporate WiFi DNS"
add chain=forward action=accept in-interface=vlan30-wifi dst-address=192.168.20.10 protocol=tcp dst-port=53
add chain=forward action=accept in-interface=vlan50-admin dst-address=192.168.20.10 protocol=udp dst-port=53 comment="Administration DNS"
add chain=forward action=accept in-interface=vlan50-admin dst-address=192.168.20.10 protocol=tcp dst-port=53
add chain=forward action=accept in-interface-list=ENTERPRISE-LAN out-interface-list=ENTERPRISE-WAN src-address-list=INTERNAL-NETWORKS comment="Internal internet access"
add chain=forward action=drop comment="Default deny forwarding"

# 14. SOURCE NAT

/ip firewall nat
add chain=srcnat src-address-list=INTERNAL-NETWORKS out-interface-list=ENTERPRISE-WAN action=masquerade comment="Enterprise Internet NAT"

# 15. MANAGEMENT SERVICE HARDENING

/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=yes
set api disabled=yes
set api-ssl disabled=yes
set ssh address=192.168.99.0/24
set winbox address=192.168.99.0/24
set www-ssl disabled=yes

/ip ssh
set strong-crypto=yes

/ip neighbor discovery-settings
set discover-interface-list=none

/tool mac-server
set allowed-interface-list=none

/tool mac-server mac-winbox
set allowed-interface-list=none

# 16. VERIFICATION COMMANDS

# /interface print
# /interface vlan print
# /ip address print
# /ip route print
# /ip dhcp-client print detail
# /ip dhcp-server print
# /ip dhcp-server lease print
# /ip firewall filter print stats
# /ip firewall nat print stats
# /ip dns print

# 17. CONFIGURATION EXPORT

# /export file=enterprise-ccr-reference

# END OF BASELINE CONFIGURATION
