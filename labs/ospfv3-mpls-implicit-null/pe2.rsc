/system/identity/set name=PE2
/ip/address/add address=10.25.255.3/32 interface=lo
/ipv6/address/add address=fd25:8950:0:ff::3/128 interface=lo advertise=no
/ipv6/address/add address=fd25:8950:0:23::3/64 interface=ether3 advertise=no

/routing/ospf/instance/add name=lab-v3 version=3 router-id=10.25.255.3
/routing/ospf/area/add name=lab-backbone instance=lab-v3 area-id=0.0.0.0
/routing/ospf/interface-template/add area=lab-backbone interfaces=lo passive
/routing/ospf/interface-template/add area=lab-backbone interfaces=ether3 type=ptp

/ip/address/add address=10.25.2.1/30 interface=ether2
/ipv6/route/add dst-address=fd25:8950:0:be::3/128 blackhole
/routing/filter/rule/add chain=lab-ce-export rule="if (dst == 10.25.2.0/30 || dst == fd25:8950:0:be::3/128) { accept; }"

/routing/bgp/instance/add name=lab-ibgp as=65025 router-id=10.25.255.3
/routing/bgp/connection/add name=mesh-pe1 instance=lab-ibgp disabled=no local.role=ibgp local.address=fd25:8950:0:ff::3 remote.address=fd25:8950:0:ff::1/128 remote.as=65025 multihop=yes listen=yes connect=yes afi=ip,ipv6 nexthop-choice=force-self output.redistribute=connected,static output.filter-chain=lab-ce-export

# Enable IPv6 LDP and MPLS input on the core links only.
/mpls/settings/set propagate-ttl=yes
/mpls/interface/add interface=ether1 input=no
/mpls/interface/add interface=ether2 input=no
/mpls/interface/add interface=ether3 input=yes
/mpls/ldp/add afi=ipv6 lsr-id=10.25.255.3 transport-addresses=fd25:8950:0:ff::3 use-explicit-null=no disabled=no
/mpls/ldp/interface/add interface=ether3 afi=ipv6
