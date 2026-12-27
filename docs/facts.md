# facts.yaml documentation

Each host has one facts file: `hosts/<name>/facts.yaml`. Only hosts have facts files.

## 1. What counts as a fact
A fact is something that is true about a host that you can't get more reliably from the host itself, or another file in the repo, and that changes only when someone deliberately changes it.

For example, a `facts.yaml` may include (but is not limited to):
- Provider
- Region
- Public IP
- Role
- Host context (why it exists)

`facts.yaml` may **NOT** include (but is not limited to):
- Kernel version
- Uptime
- Disk usage
- Installed packages
- TODOs

## 2. `core:` is required
The first block in **every** `facts.yaml` must be `core:`. Core mapping entries include:
- **kind** (always `host`)
- **name** (must match the directory name under `hosts/`)
- **summary** (one line: what the host is for)
- **verified** (when were the facts last checked? `YYYY-MM-DD`)

**Core mapping entries should never be guessed. If any core entry is missing, the facts are deemed invalid.**

For example, `hosts/debian-us-east-1/facts.yaml`:
```yaml
core:
  kind: host
  name: debian-us-east-1
  summary: VPS hosting a static website
  verified: 2026-12-17
```

Only update `verified` after checking every entry in the file.

## 3. Optional entries
Everything outside `core:` is optional. If a value is unknown, leave the entry out. Use these names when they apply:
```yaml
provider: Linode
region: us-east
role: web
network:
  address: www.example.com
context: Why this host exists.
```

`network.address` is the public hostname or IP that Ansible will connect to.

## 4. Ansible conflicts
Since Ansible has its own "facts", it is important to distinguish the two:

- Ansible facts:
  - Auto-gathered host data
  - Subject to change unintentionally
  - Collected from the respective host
- `facts.yaml`
  - Manual data entries
  - Does not change unless intentional
  - Lives inside the GitHub repo

The Ansible inventory will get its host data from `facts.yaml`, never the other way around. The script that does this has not been written yet.

## 5. Secrets
This repo is public. Secrets NEVER live in `facts.yaml`, although it may *point to where secrets are*.

These also stay out:
- Internal or VPN addresses
- Admin usernames
- Nonstandard SSH ports
- The real IP of a host behind a proxy or CDN

SSH usernames and ports belong in `~/.ssh/config`, which Ansible uses through SSH.
