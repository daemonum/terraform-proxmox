#!/bin/bash
set -euo pipefail

# Deploy Runner
echo "==> Applying runner infrastructure..."
cd "$(dirname "$0")"
tofu init

echo "==> Planning..."
if tofu plan -detailed-exitcode -out=tfplan; then
  echo "==> No infrastructure changes needed (runner already up to date)."
else
  plan_exit=$?
  if [ "$plan_exit" -eq 2 ]; then
    # exit code 2 = changes to apply
    echo ""
    read -rp "==> Review the plan above. Press ENTER to apply, or Ctrl-C to abort: "
    echo "==> Applying..."
    tofu apply

    echo "==> Waiting for runner LXC to come online..."
    sleep 20
  else
    # exit code 1 = real error
    echo "==> Plan failed with an error." >&2
    exit 1
  fi
fi

# Configure with Ansible
echo "==> Cloning Ansible repo..."
rm -rf /tmp/ansible
git clone git@github.com:daemonum/platform-ansible.git /tmp/ansible
cd /tmp/ansible

echo "==> Deploy and configure GitHub Actions Runner..."
ansible-galaxy collection install -r requirements.yml
ansible-playbook \
  -u root \
  -i inventories/hosts.ini \
  -e "ansible_host=${ACTIONS_RUNNER_IP_ADDRESS}" \
  -e "actions_runner_token=${ACTIONS_RUNNER_TOKEN}" \
  -e "actions_runner_url=${ACTIONS_RUNNER_URL}" \
  -e "sops_age_key=${SOPS_AGE_KEY}" \
  playbooks/actions_runner/deploy.yml

echo "==> Cleaning up..."
rm -rf /tmp/ansible

echo "==> Bootstrap complete."
