#!/usr/bin/env bash
# Builds the repro from the issue and the repo's sample apps with GenerateDocumentationFile on,
# and lists the warnings the compiler reports inside generated files.
set -uo pipefail
out="$RUNNER_TEMP/out"; mkdir -p "$out"
cp -r .github/tmp-2587/Repro "$RUNNER_TEMP/repro"

count() {
  local label=$1 dir=$2 log="$out/$1.log" gen="$out/$1.generated-warnings.txt" name
  if ! dotnet build "$dir" > "$log" 2>&1; then
    echo "::error::$label failed to build"; grep -E "error" "$log" | sort -u | head -20; return 1
  fi
  grep -E '\.g\.cs\([0-9]+,[0-9]+\): warning' "$log" | sed -E 's/ \[[^][]*\]$//; s/^[[:space:]]+//; s#^.*/##' | sort -u > "$gen"
  echo "== $label: $(wc -l < "$gen") warning(s) in generated files"
  grep -oE 'warning CS[0-9]+' "$gen" | sort | uniq -c
  name=$(basename "$(ls "$dir"/*.csproj)" .csproj)
  find "$dir/bin" -name "$name.xml" -exec cp {} "$out/$label.doc.xml" \;
  return 0
}

rc=0
count Repro "$RUNNER_TEMP/repro" || rc=1
cat "$out/Repro.generated-warnings.txt"
for app in TestServerlessApp TestServerlessApp.NET8 TestServerlessApp.ALB TestCustomAuthorizerApp TestExecutableServerlessApp TestHostBuilderApp; do
  perl -0pi -e 's/<PropertyGroup>/<PropertyGroup><GenerateDocumentationFile>true<\/GenerateDocumentationFile>/' "Libraries/test/$app/$app.csproj"
  count "$app" "Libraries/test/$app" || rc=1
done
exit $rc
