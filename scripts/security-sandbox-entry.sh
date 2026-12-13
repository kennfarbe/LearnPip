#!/usr/bin/env bash
set -euo pipefail
mkdir -p /tmp/work
cp -R /input /tmp/work/source
ln -s /trusted-scripts /tmp/work/scripts
cd /tmp/work
if [[ ${1:?} == npm ]]; then
  status=0
  for component in root web; do
    directory=source
    [[ $component == root ]] || directory=source/frontend/web
    for scope in production development; do
      bash scripts/npm-security-audit.sh "$directory" "$component" "$scope" || status=1
    done
  done
  cp source/package.json source/package-lock.json .
  bash scripts/try-security-overrides.sh
  exit "$status"
fi
# Docker runs the audit as a numeric UID with a read-only root filesystem.
# .NET and NuGet need writable per-user data and runtime directories.
export HOME=/tmp/dotnet-home XDG_DATA_HOME=/tmp/dotnet-home/data XDG_RUNTIME_DIR=/tmp/dotnet-home/run
export DOTNET_GENERATE_ASPNET_CERTIFICATE=false
install -d -m 700 "$HOME" "$XDG_DATA_HOME" "$XDG_RUNTIME_DIR"
if ! dotnet restore source/backend/LearnPip.sln > /output/nuget-restore.log 2>&1; then
  echo 'NuGet restore incomplete inside isolated audit sandbox.' >&2
  exit 2
fi
if ! dotnet list source/backend/LearnPip.sln package --vulnerable --include-transitive --format json > /output/nuget.json 2> /output/nuget-error.log; then
  echo 'NuGet vulnerability lookup incomplete inside isolated audit sandbox.' >&2
  exit 2
fi
