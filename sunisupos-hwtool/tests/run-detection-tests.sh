#!/usr/bin/env bash
set -euo pipefail

tool=${1:-./sunisupos-hwtool}
test_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

assert_profile() {
    local fixture=$1
    local expected=$2
    shift 2
    local output
    output=$(env SUNISUPOS_HWTOOL_GPU_FIXTURE="$test_dir/$fixture" \
        SUNISUPOS_HWTOOL_VIRT=none SUNISUPOS_HWTOOL_BROADCOM=0 \
        "$@" "$tool" --recommended)
    grep -q "  $expected:" <<< "$output" || {
        printf 'Expected profile %s for fixture %s\n%s\n' "$expected" "$fixture" "$output" >&2
        exit 1
    }
}

assert_profile intel-only.lspci intel_i915 env
assert_profile intel-nvidia.lspci intel_i915 env
assert_profile intel-nvidia.lspci nvidia_open env
assert_profile amd.lspci amd_amdgpu env

vm_output=$(SUNISUPOS_HWTOOL_GPU_FIXTURE="$test_dir/intel-only.lspci" \
    SUNISUPOS_HWTOOL_VIRT=oracle SUNISUPOS_HWTOOL_BROADCOM=0 \
    "$tool" --recommended)
grep -q '  vm_virtualbox:' <<< "$vm_output"

broadcom_output=$(SUNISUPOS_HWTOOL_GPU_FIXTURE="$test_dir/intel-only.lspci" \
    SUNISUPOS_HWTOOL_VIRT=none SUNISUPOS_HWTOOL_BROADCOM=wl \
    "$tool" --recommended)
grep -q '  broadcom_wl:' <<< "$broadcom_output"

# The old fixture names remain supported for transition-era test harnesses.
legacy_output=$(MYLASTARCH_HWTOOL_GPU_FIXTURE="$test_dir/amd.lspci" \
    MYLASTARCH_HWTOOL_VIRT=none MYLASTARCH_HWTOOL_BROADCOM=0 \
    "$tool" --recommended)
grep -q '  amd_amdgpu:' <<< "$legacy_output"

printf 'All simulated hardware detection tests passed.\n'
