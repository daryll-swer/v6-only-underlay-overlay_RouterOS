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

/routing/bgp/instance/add name=lab-ibgp as=65025 router-id=10.25.255.2
/routing/bgp/connection/add name=mesh-pe1 instance=lab-ibgp disabled=no local.role=ibgp local.address=fd25:8950:0:ff::2 remote.address=fd25:8950:0:ff::1/128 remote.as=65025 multihop=yes listen=yes connect=yes afi=ip,ipv6 nexthop-choice=force-self
/routing/bgp/connection/add name=mesh-pe2 instance=lab-ibgp disabled=no local.role=ibgp local.address=fd25:8950:0:ff::2 remote.address=fd25:8950:0:ff::3/128 remote.as=65025 multihop=yes listen=yes connect=yes afi=ip,ipv6 nexthop-choice=force-self
