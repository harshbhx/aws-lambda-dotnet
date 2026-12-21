#!/usr/bin/env bash
# Applies an "almost right" version of the fix and checks that the new test rejects it.
set -uo pipefail
f=Libraries/src/Amazon.Lambda.Annotations.SourceGenerator/Templates/LambdaFunctionTemplateCode.cs
case "$1" in
  braces)      # what the closed PR 2592 did: keep the cref, write generics with braces
    sed -i "/lambdaMethod\.Name}(/s/p => p\.Type\.FullName/p => p.Type.FullName.Replace('<', '{').Replace('>', '}')/" "$f" ;;
  unescaped-c) # <c> without escaping the generic arguments
    sed -i -E '/lambdaMethod\.Name\}/s/<see cref=\\"(.*)\\"\/>/<c>\1<\/c>/' "$f" ;;
esac
if git diff --quiet -- "$f"; then echo "::error::variant was not applied"; exit 1; fi
git diff -U0 -- "$f" | grep '^[+-] '
if dotnet test "$TESTS" -f net10.0 --filter "FullyQualifiedName~GeneratedDocumentationTests" --logger "console;verbosity=normal" > test.log 2>&1; then
  echo "::error::the new test passed against this variant"; tail -30 test.log; exit 1
fi
grep -E "Generated code produced warnings|_Generated\.g\.cs\(|Total tests|     Failed:|error CS" test.log | sed 's#/tmp/[^ ]*/##' | sort -u | head -40
grep -q "Generated code produced warnings" test.log || { echo "::error::failed for another reason"; tail -60 test.log; exit 1; }
