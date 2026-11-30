/system/identity/set name=P1
/ip/address/add address=10.25.255.2/32 interface=lo
/ipv6/address/add address=fd25:8950:0:ff::2/128 interface=lo advertise=no
/ipv6/address/add address=fd25:8950:0:12::2/64 interface=ether2 advertise=no
/ipv6/address/add address=fd25:8950:0:23::2/64 interface=ether3 advertise=no

/routing/ospf/instance/add name=lab-v3 version=3 router-id=10.25.255.2
/routing/ospf/area/add name=lab-backbone instance=lab-v3 area-id=0.0.0.0
/routing/ospf/interface-template/add area=lab-backbone interfaces=lo passive
/routing/ospf/interface-template/add area=lab-backbone interfaces=ether2 type=ptp
/routing/ospf/interface-template/add area=lab-backbone interfaces=ether3 type=ptp

# Enable IPv6 LDP and MPLS input on the core links only.
/mpls/settings/set propagate-ttl=yes
/mpls/interface/add interface=ether1 input=no
/mpls/interface/add interface=ether2 input=yes
/mpls/interface/add interface=ether3 input=yes
/mpls/ldp/add afi=ipv6 lsr-id=10.25.255.2 transport-addresses=fd25:8950:0:ff::2 use-explicit-null=no disabled=no
/mpls/ldp/interface/add interface=ether2 afi=ipv6
/mpls/ldp/interface/add interface=ether3 afi=ipv6
