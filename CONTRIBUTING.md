# Contributing to Workspace Management System

Thank you for your interest in contributing! We welcome contributions from the community, whether it's bug reports, feature requests, documentation, or code.

## Code of Conduct

Please note that this project is released with a [Contributor Code of Conduct](CODE_OF_CONDUCT.md). By participating in this project you agree to abide by its terms.

## Getting Started

### Prerequisites

- Git
- AWS Account with appropriate permissions
- Terraform (≥ 1.0)
- Kubernetes CLI (kubectl)
- Python 3.9+
- Docker (for local testing)

### Local Development Setup

```bash
# 1. Fork and clone the repository
git clone https://github.com/yourusername/workspace-management-system.git
cd workspace-management-system

# 2. Create a Python virtual environment
python3 -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate

# 3. Install development dependencies
pip install -r kubernetes/workspace_controller/workspace-api/requirements.txt
pip install pytest pytest-cov flake8 black

# 4. Copy and configure environment
cp .env.example .env
# Edit .env with your test AWS account credentials
```

### Running Tests

```bash
# Unit tests
pytest tests/

# With coverage
pytest --cov=app tests/

# Lint code
flake8 app/
black --check app/

# Format code
black app/
```

## Types of Contributions

### 🐛 Bug Reports

Found a bug? Please report it by creating an issue with:

1. **Clear description** of the bug
2. **Steps to reproduce** the issue
3. **Expected behavior** vs. actual behavior
4. **Environment details** (OS, Python version, Kubernetes version, etc.)
5. **Screenshots or logs** if applicable

### 💡 Feature Requests

Have an idea? We'd love to hear it! Please create an issue with:

1. **Clear description** of the feature
2. **Use case** - why you need this feature
3. **Proposed implementation** (if you have ideas)
4. **Alternative approaches** you've considered

### 📚 Documentation

Documentation improvements are always welcome!

- Fix typos or unclear explanations
- Add examples or clarifications
- Improve API documentation
- Create tutorials or guides

To contribute documentation:

1. Edit the files in the `docs/` directory
2. Follow Markdown best practices
3. Include code examples where relevant
4. Submit a pull request

### 💻 Code Contributions

#### For Small Changes (Bug Fixes, Minor Features)

1. Fork the repository
2. Create a feature branch: `git checkout -b fix/your-fix-name`
3. Make your changes
4. Write or update tests
5. Run linting: `flake8` and `black`
6. Commit with clear messages: `git commit -m "Fix: clear description of change"`
7. Push to your fork
8. Create a Pull Request with description

#### For Large Features

1. **Create an issue first** to discuss the feature
2. Wait for approval from maintainers
3. Create a feature branch: `git checkout -b feature/your-feature-name`
4. Implement with tests
5. Update documentation
6. Submit PR with reference to the issue

### 🔧 Areas for Contribution

**High Priority:**
- [ ] Security improvements and audit findings
- [ ] Performance optimizations
- [ ] Network policy implementations
- [ ] Pod security standards
- [ ] Comprehensive error handling

**Medium Priority:**
- [ ] Multi-cloud support (GCP, Azure)
- [ ] Enhanced monitoring and metrics
- [ ] CLI tool development
- [ ] Workspace templates
- [ ] OpenClaw integration

**Lower Priority:**
- [ ] Documentation and examples
- [ ] UI/UX improvements
- [ ] Plugin system design
- [ ] Additional workspace types

## Commit Guidelines

Please follow these commit message conventions:

```
Type: Subject (50 chars or less)

Detailed explanation (wrap at 72 chars)

Fixes #issue-number
```

**Types:**
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation
- `style:` - Code style (formatting, missing semicolons, etc.)
- `refactor:` - Code refactoring
- `test:` - Adding or updating tests
- `chore:` - Build process, dependencies, tooling

**Examples:**
```
feat: Add support for custom workspace templates

Implement template system allowing users to create
pre-configured workspace environments.

Fixes #42
```

```
fix: Resolve port detector timeout issue

The port detector was hanging on pods without
exposed ports. Added timeout handling.
```

## Pull Request Process

1. **Update the README.md** with any new features or configuration changes
2. **Update documentation** in `docs/` if needed
3. **Add tests** for new functionality
4. **Ensure tests pass**: `pytest tests/`
5. **Check linting**: `flake8` and `black`
6. **Fill out the PR template** with:
   - Description of changes
   - Type of change (bugfix, feature, etc.)
   - Motivation and context
   - How to test the changes
   - Checklist of items completed
7. **Link to related issues**: `Fixes #issue-number`
8. **Ensure CI/CD passes** (when automated testing is set up)

### PR Checklist

Before submitting a PR, ensure:

- [ ] My code follows the style guidelines
- [ ] I have performed a self-review
- [ ] I have commented complex code sections
- [ ] I have updated relevant documentation
- [ ] My changes generate no new linting warnings
- [ ] I have added tests for new functionality
- [ ] All new and existing tests pass
- [ ] I have updated the CHANGELOG (if applicable)

## Code Style Guidelines

### Python

- Follow [PEP 8](https://pep8.org/)
- Use `black` for formatting: `black app/`
- Use `flake8` for linting: `flake8 app/`
- Max line length: 88 characters (black default)
- Type hints are encouraged for new code

```python
# Good
def create_workspace(namespace: str, config: Dict[str, Any]) -> Workspace:
    """Create a new workspace in the cluster."""
    # Implementation
    pass

# Avoid
def create_workspace(namespace, config):
    """Create a new workspace in the cluster."""
    # Implementation
    pass
```

### Kubernetes YAML

- Use 2-space indentation
- Include descriptive labels and annotations
- Follow naming conventions: `workspace-component-type`
- Include resource limits and requests
- Add comments for non-obvious configurations

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: workspace-example
  labels:
    app: workspace
    component: example
spec:
  containers:
  - name: app
    image: myapp:latest
    resources:
      limits:
        cpu: "1"
        memory: "512Mi"
      requests:
        cpu: "500m"
        memory: "256Mi"
```

### Terraform

- Format with `terraform fmt`
- Use descriptive variable names
- Include comments for complex logic
- Use modules for reusable components

```hcl
# Good
resource "aws_eks_cluster" "workspace_cluster" {
  name              = var.cluster_name
  role_arn          = aws_iam_role.cluster_role.arn
  vpc_config {
    subnet_ids = concat(aws_subnet.public[*].id, aws_subnet.private[*].id)
  }
  tags = {
    Name        = var.cluster_name
    Environment = var.environment
  }
}
```

## Testing

### Unit Tests

Write tests for new functions and features:

```python
import pytest
from app.workspace.service import create_workspace

def test_create_workspace_success():
    """Test successful workspace creation."""
    result = create_workspace(namespace="test", repo_url="https://...")
    assert result is not None
    assert result.status == "pending"

def test_create_workspace_invalid_input():
    """Test workspace creation with invalid input."""
    with pytest.raises(ValueError):
        create_workspace(namespace="", repo_url="invalid")
```

### Integration Tests

Test Kubernetes integration:

```bash
# Deploy to test cluster
kubectl apply -f kubernetes/base/apps/test-deployment.yaml

# Run integration tests
pytest tests/integration/
```

### Manual Testing

For changes affecting deployment:

```bash
# Test in local environment
bash deploy.sh

# Verify in cluster
kubectl get pods -n workspace-system
```

## Security

### Reporting Security Issues

**Do NOT** open public issues for security vulnerabilities. Instead, email security@yourdomain.com with:

1. Description of the vulnerability
2. Steps to reproduce
3. Potential impact
4. Suggested fix (if any)

We will review and respond within 48 hours.

### Security Best Practices

When contributing code:

- Never commit sensitive data (keys, tokens, passwords)
- Validate and sanitize user inputs
- Use HTTPS for external communications
- Follow principle of least privilege
- Keep dependencies up to date
- Add security checks to CI/CD

## Documentation

All public functions should have docstrings:

```python
def deploy_workspace(name: str, repo_url: str) -> dict:
    """
    Deploy a new workspace to the Kubernetes cluster.
    
    Args:
        name: Unique workspace identifier
        repo_url: Git repository URL to clone
        
    Returns:
        dict: Workspace configuration and access details
        
    Raises:
        ValueError: If name or repo_url is invalid
        KubernetesError: If cluster communication fails
    """
    # Implementation
    pass
```

## Community

- **GitHub Issues**: For bugs and features
- **GitHub Discussions**: For Q&A and general discussion
- **Email**: [your-email@yourdomain.com](mailto:your-email@yourdomain.com)

## Recognition

Contributors will be recognized in:
- GitHub Contributors page
- CONTRIBUTORS.md file
- Release notes (for significant contributions)

## License

By contributing to this project, you agree that your contributions will be licensed under the same license as the project (see [LICENSE](LICENSE)).

---

**Thank you for contributing to the Workspace Management System!** 🎉

For questions, feel free to reach out to the maintainers or open a discussion.
