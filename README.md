# Project Nortia
Successor to Project Northstar. Infrastructure for personal projects and my homelab.

This repo exists for two reasons:
1. To build infrastructure I can use for my own projects
2. To show how I work: DevOps, sysadmin, and general workflow.

Although this is a homelab, the repo is treated like production wherever that makes sense. This means that conventions come first, and tooling (like CI/CD) comes when it's actually needed.

**Project Northstar** was what first got me interested in system administration as a career path. It was where I first explored a lot of concepts, like DNS and TLS, and tools like HashiCorp Vault and Ansible.
Since this was my first homelab, it eventually became too much to maintain, since at that point I had not developed the necessary skills and discipline to stick to a proper development workflow.
**Nortia** is **NOT** a continuation of Project Northstar, just a reiteration of it.

## Status
>Preflight

[#1](https://github.com/mxhml/nortia/issues/1)
[#3](https://github.com/mxhml/nortia/issues/3)


## Repository Structure
[`ansible/`](ansible/)  -   Inventories, playbooks, roles
[`config/`](config/)    -   Config files and templates
[`docs/`](docs/)    -   Plans, decisions, context, and anything else that needs explaining
[`k8s`](k8s/)   -   *Planned*
[`scripts/`](scripts/)  -   Scripts, sorted by language
[`static/`](static/)    -   Static website files *planned*

## Conventions

### Git
- Commit messages are short, concise, and explain what the commit does or achieves: 
  - `add sshd config and bootstrap script` ([14f630a](https://github.com/MXHML/nortia/commit/14f630ae215aa2be8ea3fb6ab3bb9ad22fe7df9f))
  - `add common functions and ansible bootstrap script` ([13f8bdc](https://github.com/MXHML/nortia/commit/13f8bdc795711b876543da83acac69e4ad975906))
- One change per commit
- Pushes are scanned for secrets and internal IPs. Install `gitleaks`, then run `git config core.hooksPath scripts/hooks` once per clone
- Work is tracked in [issues](https://github.com/mxhml/nortia/issues)

### Code
- Everything should be idempotent (where it makes sense). If running it twice breaks something, it's a bug.
- Bash scripts should pass `shellcheck`(1) as a minimum requirement.
- Shared bash functions go in [`common.sh`](scripts/bash/common.sh)
- Keep it simple and don't slop it up
- All functions MUST have a usage doc above it. e.g.:  
```bash
#foobar: do a thing, then another thing  
#
#foobar does x to y using z  
#
#EXIT CODES  
#0  OK  
#1  ERR
foobar(){
  echo "Hello, world!"
}
```


### Docs
This repo is public, and git history is permanent. Passwords, tokens, and private keys NEVER get committed, even temporarily. This should go without saying, but it is an important point to make, since this extends to internal things like IP addresses as well.

### Robots
- Reference [AGENTS.md](AGENTS.md)

