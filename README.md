# IPv6-only underlay and overlay with RouterOS

Six containerlab variants show how IPv4 traffic can cross a core whose transit interfaces and routing sessions use IPv6. Each variant uses the same topology.

```text
CE1 ── PE1 ── P1 ── PE2 ── CE2
```

The core links have IPv6 addressing only. Depending on the variant and link, they carry IPv4 in native Ethernet frames or in MPLS. CE1 and CE2 are Alpine hosts. PE1, P1 and PE2 run MikroTik RouterOS CHR 7.25.2.

## Run a lab

Use a Linux environment with Docker and containerlab 0.82.0 or newer. Containerlab must support the [`mikrotik_chr` kind](https://containerlab.dev/manual/kinds/mikrotik_chr/). The pinned CHR and Alpine images are available for ARM64 and AMD64. CHR uses KVM when available and can boot with QEMU TCG otherwise. Allow time for the first image pull and three router boots.

Run these commands in the Linux environment that hosts containerlab:

```sh
git clone https://github.com/daryll-swer/v6-only-underlay-overlay_RouterOS.git
cd v6-only-underlay-overlay_RouterOS
lab=isis-full-mesh
sudo containerlab deploy -t "labs/$lab/topology.clab.yml"
sudo containerlab inspect -t "labs/$lab/topology.clab.yml"
```

Set `lab` to any variant below. During deployment, containerlab configures CE1 and CE2 through `exec` commands in `topology.clab.yml`. PE1, P1 and PE2 each load a separate RouterOS startup file (`pe1.rsc`, `p1.rsc` and `pe2.rsc`) from the same directory.

Wait for the CHR nodes to become healthy and for routing to converge before pinging. Each variant uses a separate Docker management network. Check the management subnets in the selected YAML if Docker reports an overlap.

| Variant | IPv6 underlay | IPv6 iBGP peers | Core MPLS | CE1<>CE2 end-to-end ping |
|---|---|---|---|---:|
| `isis-full-mesh` | IS-IS Level 2 | All three routers peer | Off | 5/5 |
| `isis-bgp-free-core` | IS-IS Level 2 | PE1 and PE2 only | Off | 0/5 |
| `ospfv3-bgp-free-core` | OSPFv3 area 0 | PE1 and PE2 only | Off | 0/5 |
| `ospfv3-full-mesh` | OSPFv3 area 0 | All three routers peer | Off | 5/5 |
| `isis-mpls-implicit-null` | IS-IS Level 2 | PE1 and PE2 only | IPv6 LDP, implicit null | 5/5 |
| `ospfv3-mpls-implicit-null` | OSPFv3 area 0 | PE1 and PE2 only | IPv6 LDP, implicit null | 5/5 |

All six variants were tested in both directions on macOS 27.2.1 (Apple Silicon) with Apple container 1.7.1, containerlab 0.82.0 (local Apple compatibility patch), Docker Engine 29.9.3 and ARM64 CHR 7.25.2 under QEMU TCG. Native Linux and AMD64 were outside these live checks.

```sh
sudo docker exec "clab-$lab-ce1" ping -4 -I 10.25.1.2 -c 5 -W 1 10.25.2.2
sudo docker exec "clab-$lab-ce2" ping -4 -I 10.25.2.2 -c 5 -W 1 10.25.1.2
```

## Why the results differ

Both IGPs advertise the IPv6 loopbacks. The PEs use those loopbacks for iBGP and advertise their IPv4 CE prefixes with IPv6 next hops using [RFC 8950](https://www.rfc-editor.org/rfc/rfc8950.html#section-6.1).

In a **full mesh**, P1 learns both IPv4 CE prefixes. When a packet arrives, P1 looks up the IPv4 destination, resolves the egress PE's IPv6 next hop via the IGP and uses IPv6 Neighbor Discovery to get the adjacent PE's MAC. It then sends a native IPv4 Ethernet frame with EtherType `0x0800`. The IPv4 TTL drops by one at P1 and the packet has no outer IPv6 header.

In a **BGP-free core without MPLS**, the two PEs still peer with each other over IPv6, but P1 has no BGP session or IPv4 route to either CE prefix. P1 can forward the PEs' IPv6 BGP packets and still drop the native IPv4 pings.

In the **BGP-free core with IPv6 LDP**, the ingress PE uses the egress PE's IPv6 BGP next hop to select a transport label. P1 forwards by the MPLS label and performs penultimate-hop popping. The packet travels as MPLS (EtherType `0x8847`) from the ingress PE to P1 and as native IPv4 from P1 to the egress PE. P1 still has no IPv4 route to either CE prefix. MPLS input is disabled on management ports and on the plain IPv4 CE links. [IPv6 LDP](https://www.rfc-editor.org/rfc/rfc7552.html).

## Traceroute and packet capture

Use either MPLS variant and run the IPv4 traceroutes from the CE data addresses:

```sh
sudo docker exec "clab-$lab-ce1" traceroute -n -s 10.25.1.2 -q 1 -w 2 -m 7 10.25.2.2
sudo docker exec "clab-$lab-ce2" traceroute -n -s 10.25.2.2 -q 1 -w 2 -m 7 10.25.1.2
```

| Direction | Observed hops with either IGP |
|---|---|
| CE1 → CE2 | `10.25.1.1 → 10.25.255.2 → 10.25.255.3 → 10.25.2.2` |
| CE2 → CE1 | `10.25.2.1 → 10.25.255.2 → 10.25.255.1 → 10.25.1.2` |

MPLS TTL propagation makes P1 visible as `10.25.255.2`. When a probe expires at P1, its ICMP Time Exceeded travels towards the original egress PE, which forwards the error back to the source CE over the reverse path. [MPLS ICMP handling](https://www.rfc-editor.org/rfc/rfc3032.html#section-2.3).

To watch P1's east link, use a separate Linux terminal with the same `lab` value and host-installed `nsenter` and `tcpdump`. RouterOS `ether3` maps to Linux `eth2` in P1's container. The filter includes MPLS, ICMP and ICMPv6, UDP traceroute probes, and TCP BGP.

```sh
pid=$(sudo docker inspect -f '{{.State.Pid}}' "clab-$lab-p1")
sudo nsenter -t "$pid" -n tcpdump -eni eth2 'ether proto 0x8847 or icmp or icmp6 or udp portrange 33434-33500 or tcp port 179'
```

To remove the deployed lab and its generated state:

```sh
sudo containerlab destroy -t "labs/$lab/topology.clab.yml" --cleanup
```
