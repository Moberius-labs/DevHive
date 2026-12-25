# Getting started with the local cloud

[Français](GETTING_STARTED_FR.md) · **English** · [Deutsch](GETTING_STARTED_DE.md) · [Español](GETTING_STARTED_ES.md)

[HOWTO](HOWTO_EN.md) · [FAQ](FAQ_EN.md)

> These steps come from the code and **have not yet been run on a Proxmox server**. What you see may differ.

## What you need

- An Intel server with **Proxmox VE** installed and Internet access.
- A Linux control machine with `git`, `python3`, Ansible, Terraform 1.9 or later and an SSH key (`ssh-keygen -t ed25519`).
- A free IP address on your network for the router of the cloud.
- Memory: about 26.5 GB for all guests, not counting Proxmox.

## 1. Choose the model

| Model | Content | Choose it if |
|---|---|---|
| `vm` | 14 virtual machines | you are starting out: it is the most predictable |
| `lxc` | 11 containers and 3 VMs | memory is short |

Only one model can be deployed at a time.

## 2. Prepare the Proxmox server

Without a Proxmox subscription, first enable the "No-Subscription" repository and disable the "Enterprise" one (web interface: server → Updates → Repositories), otherwise `apt-get` fails.

On the server, as `root`:

```sh
# install git if missing: apt-get update && apt-get install -y git
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
./cloudlocal/proxmox/01-prepare-host.sh
./cloudlocal/proxmox/02-create-template.sh
```

**Expected result:** an API token displayed **only once** (write it down), then `Template 9000 is ready.`

For the `lxc` model, also run:

```sh
./cloudlocal-lxc/proxmox/02-download-ct-template.sh
```

Write down the `ct_template_file_id` line it prints.

## 3. Set up the control machine

```sh
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
cd cloudlocal/terraform          # or cloudlocal-lxc/terraform
cp terraform.tfvars.example terraform.tfvars
```

Fill in `terraform.tfvars`:

| Variable | Value |
|---|---|
| `endpoint` | `https://<Proxmox address>:8006/` |
| `api_token` | the token from step 2 |
| `node_name` | the name of the Proxmox server |
| `router_external_address` | the free address, with its prefix (`192.168.1.50/24`) |
| `external_gateway` | the gateway of your network |
| `ssh_public_key` | the content of `~/.ssh/id_ed25519.pub` |
| `ct_template_file_id` | `lxc` model only |

## 4. Deploy

From the root of the repository:

```sh
./cloudlocal/start.sh vm         # or: lxc
```

Terraform shows what it will create: answer `yes`. Accept the SSH key of the router on the first connection. A full installation takes a long time.

**Back up `~/.cloudlocal-vault-pass`**: without this file, the generated passwords cannot be read.

If it stops on an error, fix the cause and run the same command again.

## 5. Check

```sh
ssh -J dev@<router> dev@192.168.47.5      # development machine
```

Open `http://<router>:8000/en.html`: the status page should show the servers online.

## 6. First program

On the development machine:

```sh
git clone https://github.com/Moberius-labs/DevHive.git
cd DevHive/cloudlocal/examples/hello-cross
./build.sh native && ./build.sh aarch64 && ./build.sh armhf
```

**Expected result:** all three builds and their tests succeed.

Next: [HOWTO](HOWTO_EN.md).
