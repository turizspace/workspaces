# 🚀 Workspace Management System - Open Source Release

We're thrilled to announce the open-source release of our **Workspace Management System** – a cloud-native platform for creating isolated, on-demand development environments similar to GitHub Codespaces!

## 📌 What is This Project?

Our Workspace Management System enables teams and organizations to:

- **Spin up instant development environments** in Kubernetes with a single command
- **Clone any repository** and wrap it in a code-server environment
- **Automatically detect and expose container ports** for seamless web preview
- **Manage isolated workspaces** with per-namespace tenant isolation
- **Deploy at scale** using cloud infrastructure (AWS EKS + Terraform)

Think GitHub Codespaces, but **open-source, self-hosted, and fully customizable**.

---

## 🎯 Key Features

✨ **Cloud-Native Architecture**
- Deploy on AWS EKS with Terraform IaC
- Multi-AZ for high availability
- Auto-scaling with Horizontal Pod Autoscaler

🔒 **Security & Isolation**
- Namespace-based tenant isolation
- RBAC-controlled access
- JWT authentication with bcrypt password hashing
- SSL/TLS with Let's Encrypt

🌐 **Networking & DNS**
- Automatic Route53 DNS registration
- Nginx Ingress for intelligent routing
- External DNS controller for dynamic DNS updates
- Per-workspace domain mapping (e.g., `workspace-abc123.yourdomain.com`)

💾 **Persistent Storage**
- EFS (Elastic File System) integration
- Storage classes for workspace data persistence
- Workspace state preservation

🎮 **Developer Experience**
- code-server (VS Code in browser)
- Automatic port detection and exposure
- Admin dashboard for workspace management
- Support for `.devcontainers.json` configuration

---

## 🏗️ Perfect For

### **Isolated Setups for AI Agents & LLMs**
Deploy dedicated workspace instances for running AI agents, LLM inference, or autonomous coding assistants with:
- **Resource isolation** - Each agent gets dedicated compute/memory
- **Network isolation** - Agents can't interfere with each other
- **Persistent state** - Agent work survives pod restarts
- **Easy monitoring** - Prometheus metrics included
- **Scalability** - Spin up 1 or 1000 agent environments

### **OpenClaw Integration** 🦅
Seamlessly integrate with OpenClaw for:
- Autonomous workspace provisioning
- Dynamic agent environment scaling
- Integrated monitoring and logging
- Unified control plane

### **Multi-Tenant SaaS Platforms**
- Provide developer environments as a service
- White-label workspace platform
- Usage-based billing integration points
- Team collaboration features

### **Enterprise DevOps**
- Internal developer platform (IDP)
- Self-service environment provisioning
- Compliance and audit logging
- Cost tracking per workspace

---

## 🚀 Quick Start

### Prerequisites
- AWS Account with appropriate permissions
- Terraform
- kubectl
- Docker (for local development)

### Deploy in 5 Steps

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/workspace-management-system.git
cd workspace-management-system

# 2. Configure your environment
cp .env.example .env
# Edit .env with your AWS credentials and domain

# 3. Deploy infrastructure & Kubernetes cluster
bash deploy.sh

# 4. Create your first workspace (via API)
curl -X POST http://localhost:3000/api/workspaces \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "my-workspace",
    "repo_url": "https://github.com/user/repo.git",
    "machine_type": "medium"
  }'

# 5. Access your workspace
# Visit: https://workspace-abc123.yourdomain.com
```

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│         AWS EKS Kubernetes Cluster              │
├─────────────────────────────────────────────────┤
│                                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  workspace-system namespace              │  │
│  │  ├─ Workspace Controller API (Flask)    │  │
│  │  ├─ Admin Dashboard                     │  │
│  │  ├─ Port Detector Service               │  │
│  │  └─ RBAC & Service Accounts             │  │
│  └──────────────────────────────────────────┘  │
│                                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  workspace-xxxxx namespaces (user spaces)   │  │
│  │  ├─ code-server pod                     │  │
│  │  ├─ Port detection sidecar              │  │
│  │  └─ Persistent volume mounts            │  │
│  └──────────────────────────────────────────┘  │
│                                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  ingress-nginx / cert-manager / ext-dns │  │
│  └──────────────────────────────────────────┘  │
│                                                  │
│  ┌──────────────────────────────────────────┐  │
│  │  monitoring (Prometheus + Grafana)       │  │
│  └──────────────────────────────────────────┘  │
│                                                  │
└─────────────────────────────────────────────────┘
         │
         ├─ AWS EFS (Persistent Storage)
         ├─ Route53 (DNS)
         ├─ ALB/NLB (Load Balancer)
         └─ VPC + Networking
```

---

## 📚 Documentation

- **[Commands Guide](docs/Commands.md)** - kubectl and debugging commands
- **[Extra Configuration](docs/ExtraReadme.md)** - Advanced setup options
- **[Terraform & Kubernetes Setup](docs/Terraform-Kube.md)** - Infrastructure details

---

## 🔧 Technology Stack

- **Infrastructure**: Terraform, AWS (EKS, EFS, Route53)
- **Container Orchestration**: Kubernetes 1.32
- **Backend API**: Python Flask 2.2.3 + Gunicorn
- **Frontend**: code-server (VS Code in browser)
- **Networking**: Nginx Ingress, External DNS, cert-manager
- **Monitoring**: Prometheus + Grafana
- **Storage**: EFS with Kubernetes CSI driver

---

## 🤝 Contributing

We welcome contributions! Whether it's:
- Bug reports
- Feature requests
- Documentation improvements
- Code contributions
- Integration with other tools (like OpenClaw)

Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

## 📝 Project Structure

```
workspace-management-system/
├── terraform/              # Infrastructure as Code (AWS EKS, VPC, storage)
├── kubernetes/             # K8s manifests for all components
│   ├── base/              # Core deployments (API, UI, RBAC)
│   ├── cert-manager/      # SSL/TLS configuration
│   └── port_detector/     # Auto port exposure service
├── docs/                   # Documentation & setup guides
├── deploy.sh              # Main deployment orchestration
└── aws_cleanup.sh         # Infrastructure teardown
```

---

## 🔐 Security

This project includes:
- ✅ JWT-based authentication
- ✅ bcrypt password hashing
- ✅ Namespace isolation
- ✅ RBAC controls
- ✅ TLS/SSL encryption
- ✅ Service account permissions

**Security Note**: Ensure proper secret management in production. Use AWS Secrets Manager or HashiCorp Vault for credentials.

---

## 📊 Roadmap

- [ ] Multi-cloud support (GCP, Azure)
- [ ] Workspace templates and presets
- [ ] Advanced RBAC with role-based workspace access
- [ ] API rate limiting and usage quotas
- [ ] Backup and disaster recovery
- [ ] Enhanced monitoring dashboards
- [ ] CLI tool for workspace management
- [ ] OpenClaw native integration
- [ ] Plugin system for extensibility

---

## 💬 Questions or Issues?

- **Issues**: GitHub Issues
- **Discussions**: GitHub Discussions
- **Email**: [your-email@yourdomain.com](mailto:your-email@yourdomain.com)

---

## 📄 License

[Choose your license - MIT, Apache 2.0, etc.]

---

## 🎉 Get Started Today!

```bash
git clone https://github.com/yourusername/workspace-management-system.git
cd workspace-management-system
bash deploy.sh
```

**Happy coding!** 🚀

---

*Workspace Management System - Bringing GitHub Codespaces-like functionality to your infrastructure.*
