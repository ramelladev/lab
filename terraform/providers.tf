# Credentials come from the environment, never from a file in this directory:
#   PROXMOX_VE_ENDPOINT   https://<host>:8006/
#   PROXMOX_VE_API_TOKEN  user@realm!tokenid=secret   (pveum user token add ...)
#   PROXMOX_VE_INSECURE   true while the Proxmox host serves its self-signed certificate
#   RANCHER_URL           https://<rancher>
#   RANCHER_TOKEN_KEY     a Rancher API token (Account & API Keys, or POST /v3/tokens)
# mise loads them from the .env file in the repo root (see .env.example).

provider "proxmox" {
  # endpoint, api_token and insecure are read from PROXMOX_VE_* in the environment.
  # Snippets are uploaded over SSH to the node (the API has no call for them),
  # so the provider needs a root SSH session to the host: the agent that already
  # holds the key you use for ssh root@<host>.
  ssh {
    agent    = true
    username = "root"
    node {
      name    = var.proxmox_node
      address = var.proxmox_node_address
    }
  }
}

provider "rancher2" {
  # api_url and token_key are read from RANCHER_URL and RANCHER_TOKEN_KEY.
  # Rancher serves its own certificate; its CA is the file the laptops import.
  ca_certs = file("${path.module}/../kubeconfig/rancher-ca.crt")
}
