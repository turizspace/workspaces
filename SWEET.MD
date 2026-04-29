- User sends POST request to `/api/pools`
- Request is validated through `@token_required` decorator
- The `create pools ()` function is called
- `_extract_pool vms_config()` processes the request data:
  - Extracts GitHub URLs and branches
  - Gets repository details
  - Processes custom image configurations
  - Validates dev container settings
  - Extracts GitHub token if provided
- `_generate_pools creates unique identifiers:
  - Generates pools vms 
  - Creates random subdomain
  - Creates namespace name
  - Generates FQDN
  - Creates random password
  - Sets build timestamp
- Creates namespace
  - `_create_namespace()` creates a new Kubernetes namespace
- Creates storage
  - `_create_persistent_volume_claim()` for pool vmsdata
  - `_create_pvc_for_registry()` for local registry
- Creates secrets and configs
  - `_create_pool vms_secret()` for credentials
  - `_create_init_script_configmap()` for initialization scripts
  - `_create_pool vms_info_configmap()` for pool vmsinfo
  - Copies port detector config and wildcard certificate
- Creates service account
  - `create_service_pool vms_account()` for pool vmspermissions
- `_create_deployment()` creates the main deployment with:
  1. Init Containers (in sequence):
     - `init-pool vms`: Clones repositories and sets up pool vms
     - `build-base-image`: Builds user's custom image using Kaniko
     - `build-wrapper-image`: Builds the final wrapper image
  2. Main Containers:
     - `code-server`: Main VS Code server container
     - `port-detector`: Container for detecting opened ports
- `_create_service()`: Creates Kubernetes service
- `_create_ingress()`: Creates ingress for external access
- When the code-server container starts, the post-start lifecycle hook runs:
  1. Docker Setup:
     - Installs Docker
     - Configures Docker daemon
     - Sets up Docker permissions
  2. Dev Container Features:
     - Processes devcontainer.json
     - Installs extensions
     - Sets up environment variables
     - Configures features (Node.js, Python, etc.)
  3. Custom Configuration:
     - Applies user settings
     - Sets up port forwarding
     - Executes post-create commands
Returns to user:
- Success status#
- pool vmsinformation including:
  - pool vmsID
  - Access URL (FQDN)
  - Repository details
  - Credentials



def detect_required_tools(devcontainer_path, dockerfile_path):
    """
    Analyze devcontainer.json and Dockerfile to determine which tools are actually needed
    """
    required_tools = set()
    
    # Check devcontainer.json first
    if os.path.exists(devcontainer_path):
        try:
            with open(devcontainer_path) as f:
                devcontainer = json.load(f)
                
            # Check features section
            features = devcontainer.get('features', {})
            for feature in features:
                required_tools.add(feature.lower())
                
            # Check customizations and extensions
            if 'customizations' in devcontainer:
                extensions = devcontainer.get('customizations', {}).get('vscode', {}).get('extensions', [])
                for ext in extensions:
                    if 'python' in ext.lower():
                        required_tools.add('python')
                    elif 'go' in ext.lower():
                        required_tools.add('go')
                    elif 'node' in ext.lower():
                        required_tools.add('node')
                    # Add more extension-based detection
                    
            # Check postCreateCommand for tool usage
            post_create = devcontainer.get('postCreateCommand', '')
            if isinstance(post_create, str):
                if 'npm' in post_create or 'node' in post_create:
                    required_tools.add('node')
                if 'pip' in post_create or 'python' in post_create:
                    required_tools.add('python')
                if 'go' in post_create:
                    required_tools.add('go')
                # Add more command-based detection
                
        except Exception as e:
            logger.warning(f"Error parsing devcontainer.json: {e}")
    
    # Check Dockerfile if it exists
    if os.path.exists(dockerfile_path):
        try:
            with open(dockerfile_path) as f:
                dockerfile_content = f.read()
                
            # Look for common installation patterns
            if any(pattern in dockerfile_content.lower() for pattern in ['node', 'npm', 'nvm']):
                required_tools.add('node')
            if any(pattern in dockerfile_content.lower() for pattern in ['python', 'pip']):
                required_tools.add('python')
            if 'golang' in dockerfile_content.lower() or 'go get' in dockerfile_content:
                required_tools.add('go')
            if 'mvn' in dockerfile_content.lower() or 'java' in dockerfile_content:
                required_tools.add('java')
            if 'cargo' in dockerfile_content.lower() or 'rust' in dockerfile_content:
                required_tools.add('rust')
            # Add more Dockerfile-based detection
            
        except Exception as e:
            logger.warning(f"Error analyzing Dockerfile: {e}")
    
    return required_tools

def install_dev_tools() -> str:
    """Generate script for selective tool installation"""
    return """
    function install_dev_tools() {
        local config_file="$1"
        local dockerfile="$2"
        
        if [ ! -f "$config_file" ] && [ ! -f "$dockerfile" ]; then
            return 0
        }
        
        echo "Analyzing required development tools..."
        
        # Always install basic build tools
        apt-get update && apt-get install -y \
            build-essential \
            curl \
            git \
            jq \
            && rm -rf /var/lib/apt/lists/*
            
        # Parse devcontainer.json and Dockerfile to detect required tools
        required_tools=$(python3 -c '
import json, os, sys
tools = set()

# Function to detect tools from file content
def detect_tools(content):
    tools = set()
    if "node" in content.lower() or "npm" in content: tools.add("node")
    if "python" in content.lower() or "pip" in content: tools.add("python")
    if "go " in content.lower() or "golang" in content: tools.add("go")
    if "java" in content.lower() or "mvn" in content: tools.add("java")
    if "rust" in content.lower() or "cargo" in content: tools.add("rust")
    return tools

# Check devcontainer.json
if os.path.exists(sys.argv[1]):
    with open(sys.argv[1]) as f:
        try:
            config = json.load(f)
            if "features" in config:
                tools.update(feat.lower() for feat in config["features"])
            if "postCreateCommand" in config:
                tools.update(detect_tools(config["postCreateCommand"]))
        except: pass

# Check Dockerfile
if os.path.exists(sys.argv[2]):
    with open(sys.argv[2]) as f:
        tools.update(detect_tools(f.read()))

print(",".join(tools))
' "$config_file" "$dockerfile")
        
        # Install only detected tools
        if [[ $required_tools == *"node"* ]]; then
            echo "Installing Node.js..."
            curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
            apt-get update && apt-get install -y nodejs
        fi
        
        if [[ $required_tools == *"python"* ]]; then
            echo "Installing Python..."
            apt-get update && apt-get install -y python3 python3-pip
        fi
        
        if [[ $required_tools == *"go"* ]]; then
            echo "Installing Go..."
            apt-get update && apt-get install -y golang
        fi
        
        if [[ $required_tools == *"java"* ]]; then
            echo "Installing Java..."
            apt-get update && apt-get install -y default-jdk maven
        fi
        
        if [[ $required_tools == *"rust"* ]]; then
            echo "Installing Rust..."
            curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
            source "$HOME/.cargo/env"
        fi
        
        echo "Development tools installation completed"
    }
    """

def generate_init_script(workspace_ids: dict, workspace_config: dict) -> str:
    # ... existing code ...
    
    # Add the selective tool installation function
    init_script.extend([install_dev_tools()])
    
    # Call it with both devcontainer.json and Dockerfile paths
    init_script.extend([
        'DEVCONTAINER_PATH="$USER_REPO_PATH/.devcontainer/devcontainer.json"',
        'DOCKERFILE_PATH="$USER_REPO_PATH/.devcontainer/Dockerfile"',
        'install_dev_tools "$DEVCONTAINER_PATH" "$DOCKERFILE_PATH"'
    ])
    
    # ... rest of the existing code ...