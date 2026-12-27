# mxhml.sh Portfolio Site Launch Plan

Hybrid cloud setup:
Page source lives in github, deployed to the Linode box. This may require a CI job to build it (or a cron job on the box, but the CI job is more robust)

## Pages

|Page|Purpose|Content|
| :----: | :-----: | :-----: |
|Home|First impression for a recreuiter skimming|One line on who I am, that I'm looking for a sysadmin or infrastructure internship for summer 2027, three featured projects, links to GitHub, LinkedIn, resume |
|Projects|The main evidence |A card grid of every project, each linking to its own case study page (layout TBD)|
|About|Context and personality|Cybersecurity and Networking at RWU, CIC Systems Administrator, cyber competition team, homelab background, interest in cyber law and tech policy|
|Resume|Quick scan plus download|HTML version of the resume and a PDF link, kept in sync with LinkedIn|
|Contact|Easy ways to reach me|An address on mxhml.sh, LinkedIn and GitHub. |
|Writeups (after launch)|Shows I can explain my work|Short technical notes, such as why WireGuard beat Tailscale for PJNS (source IPs stay intact) or the VMID-to-IP scheme|

## Project Showcase
What needs to be showcased:
- **My role**: What I *personally* built, versus what the club or someone else built
- **Linux and networking fundamentals**: routing, DNS, SSH, firewalls, systemd
- **Security habits**: least priviledge, default deny, key-only SSH, patching
- **Evidence**: a repo, diagram, or output, no descriptions
- **Communication**: tradeoffs explained in regular english

## Case Study Layout
1. **Header**: Project name, outcome, status (live, in progress, rebuilding, retired), tags (Proxmox, Ansible, WireGuard, etc.)
2. **Context**: The problem and the constraints in two or three sentences
3. **Architecture**: Diagram of who talks to what
4. **What I built**
5. **Decisions and tradeoffs**: Two or three choices and why, since this is where thinking shows
6. **Security Posture**: what is locked down and how
7. **Evidence**: repo link, screenshot, command output
8. **Next**: What I would do with more time

