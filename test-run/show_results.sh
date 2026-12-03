#!/bin/bash
# Prints the evidence for each open PR. Screenshot each section.
# Run from the same folder as run_tests.sh:  bash show_results.sh

# Prints chosen columns (by header name) from a Nextflow trace file
cols() {
    awk -F'\t' -v want="$2" '
        NR==1 { n=split(want, w, ","); for (i=1;i<=NF;i++) idx[$i]=i }
        { line=""; for (j=1;j<=n;j++) line=line (j>1?"\t":"") $idx[w[j]]; print line }
    ' "$1" | if command -v column >/dev/null; then column -t -s $'\t'; else cat; fi
}

for run in before after; do
    trace="$run/results_$run/reports/execution_trace.txt"
    [ -f "$trace" ] || { echo "No trace for $run ($trace)"; continue; }

    echo "=================== $run ==================="

    echo "--- PR #33: MINIMAP2 attempts (after should show exit 137 at 1 MB, then success at ~16 GB)"
    cols "$trace" name,status,exit,attempt,memory,peak_rss | awk 'NR==1 || /MINIMAP2/'

    echo "--- PR #35: stats and QC jobs (after should show the configured cpus and memory)"
    cols "$trace" name,status,cpus,memory,time,peak_rss | awk 'NR==1 || /BCFTOOLS_STATS|RTG_VCFSTATS|SV_LENGTH|SAMPLOT/'

    echo "--- Merged #31/#32 check: sample names and SV_LENGTH tag"
    cols "$trace" name | awk '/SV_LENGTH|MINIMAP2/'
    echo
done

echo "PR #34 (samplot): open after/results_after/**/multiqc_report.html, go to the Samplot section,"
echo "and check each label matches its picture. Screenshot it next to the same section from before/."
