#!/usr/bin/env bash

hosts=($(echo `nix eval .#nixosConfigurations --apply 'pkgs: builtins.concatStringsSep " " (builtins.attrNames pkgs)'` | xargs ))
 # skip=(
# # set your host as a trusted user on guest
# do it in a conttainer
# )

rsa_key="$HOME/.ssh/guesti"
export NIX_SSHOPTS="-t -i $rsa_key -o RequestTTY=force"

ans="n"
read -rp "Would you like to run nix flake update? Y/N: " ans
if [[ "$ans" == "Y" || "$ans" == "y" ]]; then
echo Okay
nix flake update
fi


for host in "${hosts[@]}"
do
fqdn="host-${host}.home.redacted.net"
if ! ping -c 1 -W 1 "$fqdn" > /dev/null 2>&1; then
echo "Error: $fqdn is offline."
exit 1
fi
# If the ping command succeeds, the script continues without printing an error
echo "Continuing, $fqdn is online"
# Check if the host is in the skip list
if [[ " ${skip[*]} " =~ " ${host} " ]];then
continue
fi
echo "$host"
nixos-rebuild boot --flake .#"${host}" --target-host "$host" --use-remote-sudo
# ssh -i "$rsa_key" "$host" 'sudo reboot -o RequestTTY=force'
ssh "$fqdn" '''git pull && nh home switch''' # I think this works. I keep forgetting to test
done
