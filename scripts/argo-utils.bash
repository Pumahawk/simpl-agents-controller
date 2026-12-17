#!/bin/bash
set -e

function _kargo() {
  local res="${1?Missing resource}"
  shift
  kubectl "$res" -n argocd application "$@"
}

function update() {
  local app="${1?Missing app}"
  local branch="${2?Missing branch}"
  local version="${3?Missing version}"

  _kargo get "$app" -oyaml | VER="$version" BR="$branch" yq '.spec.source.targetRevision = strenv(VER) | .spec.source.helm.values |= (from_yaml | .values.branch = strenv(BR) | to_string)'
}

function source_values() {
  local namespace="${1?Missing namespace}"
  local name="${2?Missing name source}"
  local app_values="${3?Missing app values file}"
  local path_chart="${4?Missing path chart}"
  helm template -f "$app_values" -n iaadstestauthority "$path_chart" | NAME="$name" NAMESPACE="$namespace" yq 'select(.kind == "Application" and .metadata.name == strenv(NAMESPACE)) | .spec.sources[] | select(.chart == strenv(NAME)).helm.values'
}

"$@"
