# OCI Free Tier Compute: Maximal Example

A Terraform configuration that deploys the largest set of compute resources available on the [Always Free tier](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) of Oracle Cloud Infrastructure (OCI): three virtual machines, with networking and daily backups.

[![Deploy to Oracle Cloud](https://oci-resourcemanager-plugin.plugins.oci.oraclecloud.com/latest/deploy-to-oracle-cloud.svg)](https://cloud.oracle.com/resourcemanager/stacks/create?zipUrl=https://github.com/RhubarbSin/terraform-oci-free-compute-maximal-example/archive/refs/tags/v0.2.1.zip)

> [!NOTE]
> The button deploys release v0.2.1, which can differ from the code and documentation on this branch. To deploy this branch, use [Option 2](#option-2-upload-a-zip-file) or [Option 3](#option-3-terraform-cli).

## Contents

- [What gets deployed](#what-gets-deployed)
- [Before you begin](#before-you-begin)
- [Deployment](#deployment)
- [Connecting to the instances](#connecting-to-the-instances)
- [Configuration](#configuration)
- [Security](#security)
- [Updating an existing stack](#updating-an-existing-stack)
- [Cleaning up](#cleaning-up)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## What gets deployed

### Instances

| | Ubuntu (2 instances) | Oracle Linux (1 instance) |
|---|---|---|
| **Shape** | `VM.Standard.E2.1.Micro` (AMD) | `VM.Standard.A1.Flex` (Ampere Arm) |
| **Image** | Latest Ubuntu 24.04 | Latest Oracle Linux 10 |
| **CPU** | 1/8 OCPU each, burstable | 2 OCPUs |
| **Memory** | 1 GB each | 12 GB |
| **Boot volume** | 50 GB each | 100 GB |
| **Public IP address** | Ephemeral | Reserved |

### Supporting resources

- A compartment that contains everything else
- A virtual cloud network (VCN) with a subnet, an internet gateway, and a network security group
- A backup policy that backs up each boot volume daily and keeps each backup for one day, to stay within the limit of five volume backups

### Free tier limits

Limits as of December 2026:

| Resource | Always Free limit | Used here |
|---|---|---|
| AMD Micro instances | 2 | 2 |
| Ampere A1 compute | 1,500 OCPU hours and 9,000 GB hours per month (2 OCPUs and 12 GB) | 2 OCPUs and 12 GB |
| Block storage | 200 GB | 200 GB |
| Volume backups | 5 | 1 per boot volume, daily |

> [!IMPORTANT]
> These limits cover the whole tenancy and apply only in its **home region**. On a paid account, anything beyond them is billed, and resources you already have count toward them.

## Before you begin

You need:

- An OCI account
- An SSH key pair; you provide the public key during deployment

For Options 1 and 2, also make sure that the Console is in your tenancy's root compartment:

1. Log in to the [OCI Console](https://cloud.oracle.com/).
2. From the navigation menu, go to **Identity & Security** → **Identity** → **Compartments**.
3. Click the name of your tenancy. The details page should describe it as "The root Compartment of the tenancy".

## Deployment

| Option | Best for | Requires local tools |
|---|---|---|
| [1. Deploy button](#option-1-deploy-button) | The quickest start | No |
| [2. ZIP file](#option-2-upload-a-zip-file) | Deploying this branch or your own changes | No |
| [3. Terraform CLI](#option-3-terraform-cli) | Existing Terraform users | Yes |

Options 1 and 2 use OCI Resource Manager, which runs Terraform for you.

### Option 1: Deploy button

1. Click **Deploy to Oracle Cloud** at the top of this page.
2. On the **Create stack** page, accept the Oracle Terms of Use and click **Next**.
3. Provide your SSH public key and click **Next**.
4. Click **Create** and wait for the job to reach the **SUCCEEDED** state.

### Option 2: Upload a ZIP file

1. On this repository's GitHub page, choose **Code** → **Download ZIP**.
2. In the OCI Console, go to **Developer Services** → **Resource Manager** → **Stacks** and click **Create stack**.
3. Under **Stack configuration**, select **.zip file**, choose the file you downloaded, and click **Next**.
4. Provide your SSH public key and click **Next**.
5. Select **Run apply**, click **Create**, and wait for the job to reach the **SUCCEEDED** state.

### Option 3: Terraform CLI

This option requires Terraform 1.5 or later and [OCI API key authentication](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/sdkconfig.htm) configured in `~/.oci/config`.

1. Clone this repository and create a file named `terraform.tfvars` in it:

   ```hcl
   tenancy_ocid   = "ocid1.tenancy.oc1..example"
   region         = "us-ashburn-1" # Your home region
   ssh_public_key = "ssh-ed25519 AAAA... you@example.com"
   ```

2. Deploy:

   ```shell
   terraform init
   terraform apply
   ```

## Connecting to the instances

The public IP addresses are in the job's outputs, or in the output of `terraform output` if you used the CLI.

| Instance | Output | Command |
|---|---|---|
| Ubuntu | `ubuntu_public_ips` | `ssh ubuntu@<address>` |
| Oracle Linux | `oracle_linux_public_ip` | `ssh opc@<address>` |

To see the instances in the Console, go to **Compute** → **Instances** and select the new compartment, named `OCI-Free-Compute-Maximal` by default.

## Configuration

| Variable | Description | Default |
|---|---|---|
| `ssh_public_key` | Public key for SSH access to the instances | Required |
| `name` | Display name for resources; also used to name the compartment | `OCI Free Compute Maximal` |
| `cidr_block` | CIDR block of the VCN, with a prefix from /16 to /30 | A random `192.168.x.0/24` block |
| `tenancy_ocid` | OCID of the tenancy | Required; set by Resource Manager |
| `region` | Region for resources; use your home region | Required; set by Resource Manager |

## Security

> [!WARNING]
> This example turns off some operating system protections and accepts traffic from any address. Review these settings before you use it for anything beyond testing.

- **Inbound traffic:** TCP ports 22, 80, and 443, and all ICMP traffic (including ping), are allowed from any address.
- **Outbound traffic:** All traffic is allowed.
- **Ubuntu:** cloud-init removes AppArmor.
- **Oracle Linux:** A kernel boot argument disables SELinux. It takes effect only after you reboot the instance.
- **Instance metadata:** The legacy v1 endpoints are disabled, so requests must use v2.

## Updating an existing stack

When you update a stack created from an earlier version of this configuration, select **Upgrade provider versions** under the advanced options when you run the job. If you use the CLI, run `terraform init -upgrade` instead.

Existing instances keep their current operating system image.

## Cleaning up

> [!CAUTION]
> Destroying the resources permanently deletes the instances and their boot volumes.

**Resource Manager**

1. Go to **Developer Services** → **Resource Manager** → **Stacks** and open the stack.
2. Click **Destroy** and confirm.
3. When the job finishes, return to **Stacks** and choose **Delete** from the stack's actions menu.

**Terraform CLI**

```shell
terraform destroy
```

## Troubleshooting

### The job fails with "out of host capacity"

Always Free capacity is not guaranteed, and Ampere A1 instances are often affected. Wait and run the job again. If you give up, [clean up](#cleaning-up) whatever was created before the failure.

### An instance has stopped or disappeared

Oracle may reclaim Always Free instances that it considers idle over a 7-day period. See [Idle Compute Instances](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) for the criteria.

## License

[MIT](LICENSE)
