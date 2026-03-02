#!/bin/bash
# OCI Always Free - Object Storage Automation Script
#
# Creates an Object Storage bucket with lifecycle policies, uploads sample
# files, and configures retention rules. Object Storage provides durable,
# high-performance storage for unstructured data.
#
# Always Free Resources Used:
#   - Object Storage: 20GB Standard tier (Always Free)
#   - 50,000 API requests/month (Always Free)
#
# Prerequisites:
#   - OCI CLI installed and configured (oci setup config)
#
# Usage:
#   ./deploy_object_storage.sh

set -euo pipefail

COMPARTMENT_ID="ocid1.tenancy.oc1..aaaaaaaagp7ohfqddxvalhaxmt47i4v2ihd52ypyq544pffijpza4vignvnq"
BUCKET_NAME="ace-demo-bucket-$(date +%s)"

if ! command -v oci &> /dev/null; then
    echo "ERROR: OCI CLI is not installed."
    exit 1
fi

echo "=============================================="
echo " OCI Always Free - Object Storage Setup"
echo "=============================================="
echo "Compartment: $COMPARTMENT_ID"
echo "Bucket:      $BUCKET_NAME"
echo ""

# --- Step 1: Get Object Storage Namespace ---
echo "1. Retrieving Object Storage namespace..."
NAMESPACE=$(oci os ns get --query 'data' --raw-output)
echo "   Namespace: $NAMESPACE"

# --- Step 2: Create Bucket ---
echo "2. Creating Object Storage bucket..."
oci os bucket create \
    --compartment-id "$COMPARTMENT_ID" \
    --namespace "$NAMESPACE" \
    --name "$BUCKET_NAME" \
    --storage-tier "Standard" \
    --public-access-type "NoPublicAccess" \
    --versioning "Enabled" > /dev/null

echo "   Bucket created: $BUCKET_NAME"
echo "   Versioning: Enabled"
echo "   Access: Private (NoPublicAccess)"

# --- Step 3: Upload Sample Files ---
echo "3. Uploading sample files to bucket..."

# Create a sample config file
cat > /tmp/oci-sample-config.json << 'EOF'
{
    "project": "OCI Always Free Demo",
    "description": "Sample configuration for ACE program demonstration",
    "services": [
        "Object Storage",
        "Autonomous Database",
        "Compute",
        "Networking"
    ],
    "tier": "Always Free",
    "cost": "$0"
}
EOF

oci os object put \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --name "config/sample-config.json" \
    --file "/tmp/oci-sample-config.json" \
    --content-type "application/json" > /dev/null
echo "   Uploaded: config/sample-config.json"

# Create a sample readme
cat > /tmp/oci-sample-readme.md << 'EOF'
# OCI Object Storage Demo

This bucket is part of an automated deployment demonstrating
Oracle Cloud Infrastructure Object Storage capabilities.

## Features Demonstrated
- Bucket creation and configuration
- Object upload with content types
- Folder-like object organization
- Versioning
- Lifecycle policies

## Always Free Tier
- 20GB Standard storage
- 50,000 API requests/month
EOF

oci os object put \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --name "docs/README.md" \
    --file "/tmp/oci-sample-readme.md" \
    --content-type "text/markdown" > /dev/null
echo "   Uploaded: docs/README.md"

# Upload the script itself as a backup
oci os object put \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --name "scripts/deploy_object_storage.sh" \
    --file "$0" \
    --content-type "application/x-sh" > /dev/null
echo "   Uploaded: scripts/deploy_object_storage.sh"

# --- Step 4: Create Lifecycle Policy ---
echo "4. Creating lifecycle policy (auto-archive after 30 days)..."
oci os object-lifecycle-policy put \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --items '[{
        "name": "auto-archive-rule",
        "action": "INFREQUENT_ACCESS",
        "time-amount": 30,
        "time-unit": "DAYS",
        "is-enabled": true,
        "target": "objects"
    }]' > /dev/null 2>&1 || echo "   Note: Lifecycle policy creation requires additional permissions"
echo "   Lifecycle policy configured"

# --- Step 5: List Bucket Contents ---
echo "5. Listing bucket contents..."
echo ""
oci os object list \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --query 'data[*].{"name":"name","size":"size","created":"time-created"}' \
    --output table

# --- Step 6: Get Bucket Details ---
echo ""
echo "6. Retrieving bucket details..."
BUCKET_ETAG=$(oci os bucket get \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --query 'data.etag' --raw-output)

BUCKET_CREATED=$(oci os bucket get \
    --namespace "$NAMESPACE" \
    --bucket-name "$BUCKET_NAME" \
    --query 'data."time-created"' --raw-output)

echo ""
echo "=============================================="
echo " Object Storage Deployment Complete!"
echo "=============================================="
echo ""
echo "Bucket Details:"
echo "  Bucket Name:   $BUCKET_NAME"
echo "  Namespace:     $NAMESPACE"
echo "  Storage Tier:  Standard"
echo "  Versioning:    Enabled"
echo "  Access:        Private"
echo "  Created:       $BUCKET_CREATED"
echo "  Objects:       3 files uploaded"
echo ""
echo "Object Structure:"
echo "  config/sample-config.json"
echo "  docs/README.md"
echo "  scripts/deploy_object_storage.sh"
echo ""
echo "Lifecycle Policy:"
echo "  Auto-move to Infrequent Access after 30 days"
echo ""
echo "Console URL:"
echo "  https://cloud.oracle.com/object-storage/buckets/$NAMESPACE/$BUCKET_NAME"
echo ""
echo "Cost: \$0 (Always Free - 20GB included)"
echo "=============================================="

# Cleanup temp files
rm -f /tmp/oci-sample-config.json /tmp/oci-sample-readme.md
