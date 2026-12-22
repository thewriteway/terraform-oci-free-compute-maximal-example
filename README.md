# OCI Free Tier Compute: Maximal Example

A Terraform configuration that deploys the largest set of compute resources available on the [Always Free tier](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) of Oracle Cloud Infrastructure (OCI): three virtual machines, with networking and daily backups.

## Contents

- [What gets deployed](#what-gets-deployed)
- [Before you begin](#before-you-begin)
- [Creating an SSH key](#creating-an-ssh-key)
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
- An SSH key pair, which you use to log in to the instances. If you don't have one, see [Creating an SSH key](#creating-an-ssh-key).

## Creating an SSH key

The instances have no passwords. You log in with a pair of matching files instead:

| File | What it is | What to do with it |
|---|---|---|
| `oci_free_tier.pub` | Public key | Provide it during deployment. It is safe to share. |
| `oci_free_tier` | Private key | Keep it on your computer. Never share or upload it. |

The commands below work in PowerShell on Windows and in a terminal on macOS or Linux. The `ssh-keygen` tool is included with Windows 10 and later, macOS, and most Linux distributions.

1. Open PowerShell (Windows) or Terminal (macOS or Linux) and create the key pair:

   ```shell
   ssh-keygen -t ed25519 -C "oci-free-tier" -f "$HOME/.ssh/oci_free_tier"
   ```

   - If you are asked whether to overwrite an existing file, answer `n`. You already have a key with this name and can use it.
   - When asked for a passphrase, enter one to protect the key, or press Enter twice for none. Nothing appears on the screen while you type.

2. Display the public key:

   ```shell
   cat "$HOME/.ssh/oci_free_tier.pub"
   ```

3. Copy the entire line. It looks like this:

   ```text
   ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA... oci-free-tier
   ```

This line is the SSH public key that you provide during [deployment](#deployment).

> [!IMPORTANT]
> Back up the private key somewhere safe. Oracle does not have a copy, and you cannot log in to the instances without it.

**Already have a key?** You can use any existing RSA, ECDSA, or Ed25519 key. Look for files ending in `.pub` in the `.ssh` folder of your home directory, and use that key's name instead of `oci_free_tier` in the commands in this document.

## Deployment

| Option | Best for | Requires local tools |
|---|---|---|
| [1. Resource Manager](#option-1-resource-manager) | Most users; OCI runs Terraform for you | No |
| [2. Terraform CLI](#option-2-terraform-cli) | Existing Terraform users | Yes |

### Option 1: Resource Manager

1. On this repository's GitHub page, choose **Code** → **Download ZIP**.
2. Log in to the [OCI Console](https://cloud.oracle.com/).
3. Make sure that you are in your tenancy's root compartment. From the navigation menu, go to **Identity & Security** → **Identity** → **Compartments** and click the name of your tenancy. The details page should describe it as "The root Compartment of the tenancy".
4. Go to **Developer Services** → **Resource Manager** → **Stacks** and click **Create stack**.
5. Under **Stack configuration**, select **.zip file**, choose the file you downloaded, and click **Next**.
6. Provide your [SSH public key](#creating-an-ssh-key), either by pasting the line you copied or by selecting the `.pub` file, and click **Next**.
7. Select **Run apply**, click **Create**, and wait for the job to reach the **SUCCEEDED** state.

### Option 2: Terraform CLI

This option requires Terraform 1.5 or later and [OCI API key authentication](https://docs.oracle.com/en-us/iaas/Content/API/Concepts/sdkconfig.htm) configured in `~/.oci/config`.

1. Clone this repository and create a file named `terraform.tfvars` in it:

   ```hcl
   tenancy_ocid   = "ocid1.tenancy.oc1..example"
   region         = "us-ashburn-1" # Your home region
   ssh_public_key = "ssh-ed25519 AAAA... oci-free-tier"
   ```

   For `ssh_public_key`, paste the whole line from [Creating an SSH key](#creating-an-ssh-key).

2. Deploy:

   ```shell
   terraform init
   terraform apply
   ```

To accept connections only from your own IP address, see [Restricting inbound connections](#restricting-inbound-connections).

## Connecting to the instances

The public IP addresses are in the job's outputs, or in the output of `terraform output` if you used the CLI.

| Instance | Output | Command |
|---|---|---|
| Ubuntu | `ubuntu_public_ips` | `ssh -i "$HOME/.ssh/oci_free_tier" ubuntu@<address>` |
| Oracle Linux | `oracle_linux_public_ip` | `ssh -i "$HOME/.ssh/oci_free_tier" opc@<address>` |

Replace `<address>` with the instance's IP address. The first time you connect, answer `yes` when asked whether to continue.

To see the instances in the Console, go to **Compute** → **Instances** and select the new compartment, named `OCI-Free-Compute-Maximal` by default.

## Configuration

| Variable | Description | Default |
|---|---|---|
| `ssh_public_key` | Public key for SSH access to the instances; see [Creating an SSH key](#creating-an-ssh-key) | Required |
| `name` | Display name for resources; also used to name the compartment | `OCI Free Compute Maximal` |
| `allowed_ip` | The only IPv4 address, or CIDR block, allowed to connect to the instances; see [Restricting inbound connections](#restricting-inbound-connections) | Any address |
| `cidr_block` | CIDR block of the VCN, with a prefix from /16 to /30 | A random `192.168.x.0/24` block |
| `tenancy_ocid` | OCID of the tenancy | Required; set by Resource Manager |
| `region` | Region for resources; use your home region | Required; set by Resource Manager |

### Restricting inbound connections

By default, the instances accept connections from any address. To accept them only from yours:

1. Find your public IPv4 address by opening <https://checkip.amazonaws.com>.
2. Add it to `terraform.tfvars`, replacing the example address:

   ```hcl
   allowed_ip = "203.0.113.7"
   ```

3. Apply the change. This also works on instances that are already deployed.

   ```shell
   terraform apply
   ```

If you use Resource Manager, enter the address under **Optional Variables** instead.

You can also set it on the command line with `terraform apply -var="allowed_ip=203.0.113.7"`, but you must then repeat the option every time. If you leave it out, the next `terraform apply` opens the instances to any address again.

- **What it covers:** SSH, HTTP, HTTPS, and ping. Websites on the instances are reachable only from your address, and the instances cannot open connections to each other.
- **If your address changes:** You can no longer connect until you update `allowed_ip` and apply again. Many home internet connections change address from time to time.
- **To allow a range:** Use a CIDR block, such as `203.0.113.0/24`.
- **To remove the restriction:** Delete the `allowed_ip` line and apply again.

## Security

> [!WARNING]
> This example turns off some operating system protections and, by default, accepts traffic from any address. Review these settings before you use it for anything beyond testing.

- **Inbound traffic:** TCP ports 22, 80, and 443, and all ICMP traffic (including ping), are allowed from any address unless you [restrict them](#restricting-inbound-connections).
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

### SSH reports "Permission denied (publickey)"

Check that you are using the right username (`ubuntu` or `opc`) and that the `-i` option points to the private key, not the `.pub` file. The key must match the public key you provided during deployment.

### SSH times out

If you set `allowed_ip`, check that it still matches your current public address. See [Restricting inbound connections](#restricting-inbound-connections).

### An instance has stopped or disappeared

Oracle may reclaim Always Free instances that it considers idle over a 7-day period. See [Idle Compute Instances](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm) for the criteria.

## License

[MIT](LICENSE)
