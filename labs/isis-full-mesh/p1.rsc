/system/identity/set name=P1
/ip/address/add address=10.25.255.2/32 interface=lo
/ipv6/address/add address=fd25:8950:0:ff::2/128 interface=lo advertise=no
/ipv6/address/add address=fd25:8950:0:12::2/64 interface=ether2 advertise=no
/ipv6/address/add address=fd25:8950:0:23::2/64 interface=ether3 advertise=no

/routing/isis/instance/add name=lab-isis afi=ipv6 areas=49.0001 system-id=0000.0000.0002 metric-type=wide disabled=no
/routing/isis/interface-template/add instance=lab-isis interfaces=lo levels=l2 passive
/routing/isis/interface-template/add instance=lab-isis interfaces=ether2 levels=l2 ptp
/routing/isis/interface-template/add instance=lab-isis interfaces=ether3 levels=l2 ptp

/routing/bgp/instance/add name=lab-ibgp as=65025 router-id=10.25.255.2
/routing/bgp/connection/add name=mesh-pe1 instance=lab-ibgp disabled=no local.role=ibgp local.address=fd25:8950:0:ff::2 remote.address=fd25:8950:0:ff::1/128 remote.as=65025 multihop=yes listen=yes connect=yes afi=ip,ipv6 nexthop-choice=force-self
/routing/bgp/connection/add name=mesh-pe2 instance=lab-ibgp disabled=no local.role=ibgp local.address=fd25:8950:0:ff::2 remote.address=fd25:8950:0:ff::3/128 remote.as=65025 multihop=yes listen=yes connect=yes afi=ip,ipv6 nexthop-choice=force-self
