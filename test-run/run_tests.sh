#!/bin/bash
#SBATCH --job-name=lrvc-test
#SBATCH --time=12:00:00
#SBATCH --mem=8G
#SBATCH --cpus-per-task=2
#SBATCH --output=lrvc-test_%j.log
#SBATCH --account=torch_pr_473_general

# Runs the pipeline twice on the same data:
#   BEFORE = current main of the main repo
#   AFTER  = test-open-prs branch (main + open PRs #33, #34, #35), with test.config
# Submit from the folder that holds this script, before.config and test.config:  sbatch run_tests.sh

set -eo pipefail   # no -u: module load can use unset variables

# ---- Edit these if needed --------------------------------------------------
INPUT="$SCRATCH/lrvc-test/data/ERR13375539.fastq.gz"
REFERENCE="$SCRATCH/lrvc-test/data/GCF_000146045.2_R64_genomic.fna"
PROFILE='singularity,slurm'
module load nextflow/25.10.2
export SBATCH_ACCOUNT=torch_pr_473_general   # account for the jobs Nextflow submits
# ----------------------------------------------------------------------------

TESTDIR="$PWD"

# BEFORE: main repo, unchanged
rm -rf before && git clone -q https://github.com/gencorefacility/long-read-variant-calling.git before
cd before
nextflow run main.nf -profile "$PROFILE" -c "$TESTDIR/before.config" \
    --input "$INPUT" --reference "$REFERENCE" --outdir results_before \
    --minimap2_preset map-ont \
    || echo "BEFORE run failed (see before/.nextflow.log)"
cd "$TESTDIR"

# AFTER: all open fixes combined, plus the forced MINIMAP2 memory failure
rm -rf after && git clone -q -b test-open-prs https://github.com/alechaber/variant-calling-pipeline-lr.git after
cd after
nextflow run main.nf -profile "$PROFILE" -c "$TESTDIR/test.config" \
    --input "$INPUT" --reference "$REFERENCE" --outdir results_after \
    --minimap2_preset map-ont \
    || echo "AFTER run failed (see after/.nextflow.log)"
cd "$TESTDIR"

echo "Done. Next: bash show_results.sh"
