#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${RATTLE_DSP:?Set RATTLE_DSP to your rattlecage checkout}"
bazel test --override_module=rattle="$RATTLE_DSP/rattle" --override_module=rattle_dsp_proofs="$RATTLE_DSP/proofs" --disk_cache="${RATTLE_BAZEL_DISK_CACHE:-$HOME/.cache/rattle-bazel-disk-cache}" //:selfdot_test
work=$(mktemp -d "${SCRATCH:-$HOME/scratch}/libsvm-check-XXXXXX")
trap 'rm -rf "$work"' EXIT
cp scripts/{measure.py,ctor.cpp} "$work"
for arm in base opt; do
  ref=$(git rev-parse 'HEAD^{commit}')
  if [[ $arm == opt ]]; then ref=${TOPIC:-perf/rbf-self-dot}; fi
  mkdir "$work/$arm"
  git -C .. archive "$ref" svm.cpp svm.h Makefile svm-train.c svm-scale.c svm-predict.c heart_scale | tar -x -C "$work/$arm"
  (cd "$work/$arm"; make; g++ -O3 -fPIC -fstack-usage -c svm.cpp -o audit.o
   grep 'Kernel::Kernel(' audit.su || true
   size -A svm-train | grep '^.text'
   g++ -O3 -fPIC -I. '-DSOURCE="svm.cpp"' ../ctor.cpp -o ctor
   g++ -O1 -g -fno-omit-frame-pointer -fsanitize=address,undefined svm.cpp svm-train.c -o san
   ./san -q heart_scale san.model
   for solver in 0 1 2 3 4; do
     ./svm-train -q -s "$solver" heart_scale "$solver.model"
     ./svm-predict heart_scale "$solver.model" "$solver.pred"
   done)
done
cd "$work"
for file in base/*.model base/*.pred; do cmp "$file" "opt/${file#base/}"; done
python3 measure.py
