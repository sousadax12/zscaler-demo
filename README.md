# Zscaler App Connectors with Azure VMSS

This Terraform project demonstrates how to deploy Zscaler App Connectors using Azure Virtual Machine Scale Sets (VMSS) with separate production and disaster recovery environments managed through Terraform workspaces.

## 🏗️ Architecture Overview

- **Zscaler Module**: Dummy module that simulates Zscaler API interactions and generates app connector secrets
- **App Connectors Module**: Deploys Azure VMSS with Zscaler App Connectors pre-configured
- **Multi-Environment**: Production (East US) and Disaster Recovery (West US) using Terraform workspaces
- **Auto-Scaling**: CPU-based scaling rules (scale out at 75%, scale in at 25%)
- **Load Balancing**: Azure Load Balancer for high availability
- **Security**: Network Security Groups with appropriate rules

## 📁 Project Structure

```
zscaler-demo/
├── main.tf                     # Root module configuration
├── variables.tf                # Root variables
├── outputs.tf                  # Root outputs
├── versions.tf                 # Provider requirements
├── terraform.tfvars.example    # Example variables file
│
├── modules/
│   ├── zscaler/               # Zscaler configuration module (dummy)
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── app-connectors/        # App Connectors VMSS module
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── cloud-init.yaml    # VM initialization script
│
├── environments/
│   ├── prod.tfvars           # Production variables
│   └── dr.tfvars             # Disaster Recovery variables
│
├── scripts/
│   └── setup-workspaces.sh   # Workspace setup script
│
└── README.md                  # This file
```

## 🚀 Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli) configured with appropriate permissions
- Azure subscription with permission to create:
  - Resource Groups
  - Virtual Networks
  - Virtual Machine Scale Sets
  - Load Balancers
  - Network Security Groups

### 1. Clone and Setup

```bash
git clone <repository-url>
cd zscaler-demo

# Make setup script executable
chmod +x scripts/setup-workspaces.sh

# Run setup script to initialize and create workspaces
./scripts/setup-workspaces.sh
```

### 2. Configure Variables

Copy the example variables file and customize:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your specific values
```

### 3. Deploy Production Environment

```bash
# Select production workspace
terraform workspace select prod

# Plan deployment
terraform plan -var-file="environments/prod.tfvars"

# Apply deployment
terraform apply -var-file="environments/prod.tfvars"
```

### 4. Deploy Disaster Recovery Environment

```bash
# Select DR workspace
terraform workspace select dr

# Plan deployment
terraform plan -var-file="environments/dr.tfvars"

# Apply deployment
terraform apply -var-file="environments/dr.tfvars"
```

## 🔧 Configuration

### Environment-Specific Settings

#### Production (`environments/prod.tfvars`)
- **Region**: East US
- **VMSS Instances**: 3-5 instances
- **VM SKU**: Standard_B2ms
- **Network**: 10.1.0.0/16

#### Disaster Recovery (`environments/dr.tfvars`)
- **Region**: West US
- **VMSS Instances**: 2-3 instances (reduced capacity)
- **VM SKU**: Standard_B2s
- **Network**: 10.2.0.0/16

### Key Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `project_name` | Project name prefix | `zscaler-demo` |
| `environment` | Environment name | Set by workspace |
| `location` | Azure region | Varies by environment |
| `vmss_instance_count_min` | Minimum VMSS instances | 2 |
| `vmss_instance_count_max` | Maximum VMSS instances | 5 |
| `vmss_instance_sku` | VM SKU for VMSS | `Standard_B2s` |
| `zscaler_cloud` | Zscaler cloud name (dummy) | `zscaler-cloud` |
| `zscaler_api_key` | Zscaler API key (dummy) | `dummy-api-key` |

## 🔐 Security Features

### Network Security
- **Network Security Groups**: Configured with minimal required rules
- **SSH Access**: Port 22 open for management (restrict source IPs in production)
- **Zscaler Traffic**: Outbound rules for ports 443 and 9090

### Identity and Access
- **Managed Identity**: System-assigned managed identity for VMSS
- **SSH Keys**: Automatically generated SSH key pairs for VM access

### Secret Management
- **App Connector Secret**: Securely passed as environment variable
- **Sensitive Outputs**: Marked as sensitive in Terraform state

## 🎯 Zscaler Integration

### Dummy Module Features
The Zscaler module simulates real Zscaler API interactions:

- Generates random app connector secret keys
- Creates provisioning key names
- Simulates connector group and policy assignment
- Provides dummy broker endpoints

### App Connector Configuration
The VMSS instances are configured with:

- **Environment Variables**:
  - `ZSCALER_APP_CONNECTOR_SECRET`: Secret key from Zscaler module
  - `ZSCALER_PROVISIONING_KEY`: Provisioning key name
  - `ZSCALER_ENVIRONMENT`: Current environment (prod/dr)

- **Service Configuration**: Systemd service for Zscaler connector
- **Health Monitoring**: Built-in health check and logging

## 📊 Monitoring and Scaling

### Auto-Scaling Rules
- **Scale Out**: When CPU > 75% for 5 minutes
- **Scale In**: When CPU < 25% for 10 minutes
- **Cooldown**: 5-minute cooldown between scaling actions

### Health Probes
- **Load Balancer Probe**: TCP probe on port 22
- **Health Check Interval**: 15 seconds
- **Probe Threshold**: 2 consecutive failures

## 🛠️ Management Commands

### Workspace Management
```bash
# List workspaces
terraform workspace list

# Create new workspace
terraform workspace new <name>

# Select workspace
terraform workspace select <name>

# Show current workspace
terraform workspace show
```

### Deployment Commands
```bash
# Initialize
terraform init

# Plan with environment file
terraform plan -var-file="environments/prod.tfvars"

# Apply with environment file
terraform apply -var-file="environments/prod.tfvars"

# Destroy environment
terraform destroy -var-file="environments/prod.tfvars"
```

### Useful Azure CLI Commands
```bash
# List VMSS instances
az vmss list-instances --resource-group <rg-name> --name <vmss-name>

# Scale VMSS manually
az vmss scale --resource-group <rg-name> --name <vmss-name> --new-capacity <count>

# Check VMSS status
az vmss show --resource-group <rg-name> --name <vmss-name>
```

## 🔍 Troubleshooting

### Common Issues

1. **Authentication Errors**: Ensure Azure CLI is logged in (`az login`)
2. **Permission Errors**: Verify Azure subscription permissions
3. **Resource Conflicts**: Check for existing resources with same names
4. **Workspace Confusion**: Always verify current workspace before operations

### Debugging VMSS

```bash
# SSH into VMSS instance (replace with actual IP)
ssh -i <private-key> azureuser@<instance-ip>

# Check Zscaler service status
sudo systemctl status zscaler-connector

# View Zscaler logs
sudo journalctl -u zscaler-connector -f

# Check environment variables
sudo systemctl show zscaler-connector --property=Environment
```

## 🧹 Cleanup

To destroy all resources:

```bash
# Destroy production
terraform workspace select prod
terraform destroy -var-file="environments/prod.tfvars"

# Destroy DR
terraform workspace select dr
terraform destroy -var-file="environments/dr.tfvars"
```

## 📝 Notes

- This is a **demonstration project** with dummy Zscaler configurations
- Replace dummy values with real Zscaler API credentials for production use
- The app connector installation is simulated - replace with actual Zscaler connector binaries
- Consider implementing proper backup and disaster recovery procedures
- Review and adjust network security rules for your specific requirements

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.