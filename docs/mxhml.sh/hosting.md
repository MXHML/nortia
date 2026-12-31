# mxhml.sh Hosting

**Decision (2026-12-27):** host the site on a Linode Nanode 1GB in Newark, without backups, for $5/mo.

## Options compared
Smallest 1 GB Linux plan with a public IPv4 address, US East, list prices on 2026-12-27:

||Linode Nanode 1GB|AWS Lightsail|Azure B2ats v2|
| :----: | :-----: | :-----: | :-----: |
|Monthly cost|$5|$7|About $12.91 (VM $6.86, IPv4 $3.65, disk $2.40)|
|vCPU|1|2 (burstable)|2 (burstable)|
|Disk|25 GB|40 GB|32 GB|
|Included transfer|1 TB|2 TB|Metered separately|

Sources: [Linode API](https://api.linode.com/v4/linode/types), [Lightsail pricing](https://aws.amazon.com/lightsail/pricing/), [Azure Retail Prices API](https://prices.azure.com/api/retail/prices) (hourly prices x 730 hours)

## Why Linode
- Lowest cost of the three, at a flat monthly price
- A static site built in CI needs very little from the server
- [Cloud Firewall](https://techdocs.akamai.com/cloud-computing/docs/cloud-firewall) is free, and [IPv6](https://techdocs.akamai.com/cloud-computing/docs/an-overview-of-ipv6-on-linode) is included for the AAAA record

**Tradeoff:** Azure and AWS are better-known names on a resume, and Azure would give more cloud networking practice.

## Why no backups
The site source lives in GitHub and Ansible will handle the server setup, so the plan is to rebuild the server instead of restoring it. This has not been tested yet.

Anything that exists only on the server, such as access logs or analytics data, would be lost. Linode backups cost $2/mo and can be turned on later.

## Server settings
|Setting|Value|
| :----: | :-----: |
|Region|Newark, NJ (`us-east`)|
|Plan|Shared CPU, Nanode 1GB|
|Image|Debian 13 (proposed)|
|Backups|Off|
|Cloud Firewall|Drop inbound by default. Allow SSH from a trusted IP only, HTTP and HTTPS from anywhere, plus ICMP and ICMPv6 (Linode's IPv6 needs ICMPv6)|


