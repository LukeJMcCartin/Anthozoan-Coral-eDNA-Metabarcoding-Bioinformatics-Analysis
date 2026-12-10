# 20261210
# Luke McCartin
# McCartinL@si.edu

#!/bin/bash

# This script depends on blastn as well as the R packages taxize, tidyverse and robis.

read -r -p "Enter the file path to your asvs in .fasta format: " file_path

echo "ASVs are in $file_path"

mamba run -n blast blastn -db ./blast_database/28S_GenBank_20261208 -query $file_path -outfmt "6 qseqid qlen sseqid slen length qcovs pident evalue" -max_target_seqs 10 -max_hsps 1 -out blast_results.txt

read -e -p "Enter the IHO Sea Area (https://www.marineregions.org/gazetteer.php?p=browser) where your data were collected (e.g. 'Caribbean Sea'): " regionOfInterest

Rscript BLAST_top_shared_taxonomy_20261210.r "$regionOfInterest"
