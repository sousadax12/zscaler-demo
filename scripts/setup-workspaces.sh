#!/bin/bash

# Zscaler App Connectors - Workspace Setup Script
# This script sets up Terraform workspaces for production and disaster recovery environments

set -e

echo "🚀 Setting up Terraform workspaces for Zscaler App Connectors..."

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

# Create workspaces
echo "🏗️  Creating workspaces..."

if terraform workspace list | grep -q "prod"; then
    echo "✅ Production workspace already exists"
else
    terraform workspace new prod
    echo "✅ Created production workspace"
fi

if terraform workspace list | grep -q "dr"; then
    echo "✅ DR workspace already exists"
else
    terraform workspace new dr
    echo "✅ Created disaster recovery workspace"
fi

# Show current workspace
echo "📍 Current workspace: $(terraform workspace show)"

# List all workspaces
echo "📋 Available workspaces:"
terraform workspace list

echo ""
echo "🎯 Next steps:"
echo "   1. Select a workspace: terraform workspace select [prod|dr]"
echo "   2. Plan deployment: terraform plan -var-file=\"environments/[prod|dr].tfvars\""
echo "   3. Apply deployment: terraform apply -var-file=\"environments/[prod|dr].tfvars\""
echo ""
echo "✨ Workspace setup completed!"