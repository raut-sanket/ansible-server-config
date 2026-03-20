# Ansible Server Configuration

Production-grade Ansible playbooks for automated server provisioning, hardening, and application deployment. Built from real infrastructure experience managing Ubuntu/Debian servers for web applications and containerized workloads.

---

## What This Does

Automates the full lifecycle of server configuration — from initial OS hardening (SSH, firewall, fail2ban) to application stack deployment (Nginx, Docker, Node.js) and monitoring agent installation (node_exporter, promtail). Eliminates manual SSH-and-configure workflows with idempotent, testable playbooks.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Control Node (CI/CD)                      │
│                                                             │
│  ansible-playbook -i inventory/production site.yml          │
│                                                             │
└──────────┬──────────────┬──────────────┬────────────────────┘
           │              │              │
     ┌─────▼─────┐ ┌─────▼─────┐ ┌─────▼─────┐
     │  web-01   │ │  web-02   │ │  worker-01│
     │           │ │           │ │           │
     │ • Nginx   │ │ • Nginx   │ │ • Docker  │
     │ • Node.js │ │ • Node.js │ │ • App     │
     │ • UFW     │ │ • UFW     │ │ • UFW     │
     │ • fail2ban│ │ • fail2ban│ │ • fail2ban│
     │ • promtail│ │ • promtail│ │ • promtail│
     └───────────┘ └───────────┘ └───────────┘
```

---

## Repository Structure

```
ansible-server-config/
├── inventory/
│   ├── production/
│   │   ├── hosts.yml
│   │   └── group_vars/
│   │       ├── all.yml
│   │       ├── webservers.yml
│   │       └── workers.yml
│   └── staging/
│       ├── hosts.yml
│       └── group_vars/
│           └── all.yml
├── roles/
│   ├── common/           # OS hardening, packages, users
│   ├── nginx/            # Nginx with SSL, reverse proxy
│   ├── docker/           # Docker CE + Compose
│   ├── nodejs/           # Node.js via nvm
│   ├── monitoring/       # node_exporter + promtail
│   └── firewall/         # UFW + fail2ban
├── playbooks/
│   ├── site.yml          # Full server setup
│   ├── deploy-app.yml    # Application deployment
│   └── rolling-update.yml
├── templates/            # Shared Jinja2 templates
├── ansible.cfg
├── requirements.yml      # Galaxy role dependencies
├── Makefile
└── README.md
```

---

## Roles Overview

| Role | Purpose |
|------|---------|
| **common** | SSH hardening, timezone, NTP, swap, sysctl tuning, admin users |
| **firewall** | UFW rules + fail2ban with custom jails |
| **nginx** | Reverse proxy, SSL termination, rate limiting, security headers |
| **docker** | Docker CE, Compose v2, log rotation, daemon.json tuning |
| **nodejs** | Node.js LTS via NodeSource, PM2 process manager |
| **monitoring** | Prometheus node_exporter + Grafana Promtail for logs |

---

## Quick Start

```bash
# Install dependencies
ansible-galaxy install -r requirements.yml

# Test connectivity
ansible -i inventory/production all -m ping

# Dry run
ansible-playbook -i inventory/production playbooks/site.yml --check --diff

# Apply
ansible-playbook -i inventory/production playbooks/site.yml

# Deploy app only
ansible-playbook -i inventory/production playbooks/deploy-app.yml -e "app_version=v1.2.3"
```

---

## Tech Stack

| Component | Version |
|-----------|---------|
| Ansible | >= 2.15 |
| Target OS | Ubuntu 22.04 / 24.04 LTS |
| Nginx | Latest stable |
| Docker | CE 24.x |
| Node.js | 20 LTS |
| Prometheus | node_exporter 1.7.x |

---

## Key Design Decisions

- **Idempotent** — Every task can be run repeatedly without side effects
- **Vault-encrypted secrets** — Sensitive variables encrypted with `ansible-vault`
- **Tag-based execution** — Run specific roles with `--tags docker,nginx`
- **Rolling updates** — `serial: 1` for zero-downtime deployments behind load balancer
- **Molecule-tested** — Role-level tests with Docker driver
