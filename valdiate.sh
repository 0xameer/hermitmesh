#!/usr/bin/env bash
root_dir="$( cd "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"
policy_file="$root_dir/policy.hujson"
token="tskey-api-kVRi54m8eF11CNTRL-mrtSnR9PmuCTLRpRDEvCuC7Y33hfbGaP"
tailnet="tail1a8ca.ts.net"
policy_file="$root_dir/policy.hujson"

output=$(curl --silent https://api.tailscale.com/api/v2/tailnet/${tailnet}/acl/validate -u "${token}:" --data-binary "@${policy_file}")

if [[ ${output} == "{}" ]]
then
    echo "No issue detected in policy file"
else
    echo "Error detected"
    echo "${output}"
    exit 1
fi
# if [[ ${output} == "{}" ]]
# then
#   echo "No issue detected in policy file"
# else
#   echo "Error detected"
#   echo "${output}"
#   exit 1
# fi
