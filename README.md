# OCI Always Free - Object Storage Automation

Automated deployment of an Oracle Cloud Object Storage bucket with versioning, lifecycle policies, and organized file uploads. **100% Always Free tier — zero cost.**

## What This Creates

| Resource | Details | Cost |
|----------|---------|------|
| **Object Storage Bucket** | Private, versioning enabled | Free (20GB) |
| **Lifecycle Policy** | Auto-archive to Infrequent Access after 30 days | Free |
| **Sample Objects** | Config, docs, and scripts uploaded in folder structure | Free |

## Prerequisites

- **OCI CLI** installed and configured (`oci setup config`)
- Or use **OCI Cloud Shell** (pre-configured, no setup needed)

## Usage

```bash
git clone https://github.com/pmady/oci-object-storage-automation.git
cd oci-object-storage-automation
chmod +x deploy_object_storage.sh
./deploy_object_storage.sh
```

## What the Script Does

1. **Retrieves** the Object Storage namespace for your tenancy
2. **Creates** a private bucket with versioning enabled
3. **Uploads** sample files in an organized folder structure
4. **Configures** lifecycle policy (auto-archive after 30 days)
5. **Lists** all uploaded objects with sizes and timestamps
6. **Outputs** bucket details and OCI Console URL

## Sample Output

```
==============================================
 Object Storage Deployment Complete!
==============================================

Bucket Details:
  Bucket Name:   ace-demo-bucket-1709341234
  Namespace:     <your-namespace>
  Storage Tier:  Standard
  Versioning:    Enabled
  Access:        Private
  Objects:       3 files uploaded

Object Structure:
  config/sample-config.json
  docs/README.md
  scripts/deploy_object_storage.sh

Lifecycle Policy:
  Auto-move to Infrequent Access after 30 days

Cost: $0 (Always Free - 20GB included)
==============================================
```

## OCI Services Demonstrated

- **OCI Object Storage** — Durable, high-performance unstructured data storage
- **Bucket Versioning** — Track and recover previous versions of objects
- **Lifecycle Policies** — Automated storage tier management
- **OCI CLI** — Command-line infrastructure automation

## Always Free Tier Limits

| Resource | Limit |
|----------|-------|
| Standard Storage | 20 GB |
| API Requests | 50,000/month |
| Infrequent Access | 20 GB |

## Cleanup

```bash
# Delete all objects and the bucket
oci os bucket delete \
    --namespace <YOUR_NAMESPACE> \
    --bucket-name <YOUR_BUCKET_NAME> \
    --empty --force
```

## Related

- [oci-autonomous-db-apex](https://github.com/pmady/oci-autonomous-db-apex) — Autonomous Database + Oracle APEX
- [oci-vm-quickstart-k8s](https://github.com/pmady/oci-vm-quickstart-k8s) — Networking + Compute VM
