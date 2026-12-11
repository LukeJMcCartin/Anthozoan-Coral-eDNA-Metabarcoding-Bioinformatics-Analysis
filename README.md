# Anthozoan-Coral-eDNA-Metabarcoding-Bioinformatics-Analysis

## December 2026

The database has been updated previously with publication of [McCartin et al., 2024; PeerJ](https://doi.org/10.7717/peerj.18607) and [McCartin et al., 2026; Molecular Ecology Resources](https://doi.org/10.1111/1755-0998.70130). For the foreseeable future the database will be updated on a biannual basis and whenever I am aware of large submissions of 28S data to GenBank. The data for this curated database is all scraped from NCBI NT.

The root directory contains a shell script that conducts taxonomic assignment using BLAST and the most updated version of the database. Instructions for using this tool can be found [on my website](https://lukejmccartin.github.io/referencedatabase/).

## September 2025

Code and reference barcode training set files associated with McCartin et al. 2024 "Nuclear eDNA Metabarcoding Primers for Anthozoan Coral Biodiversity Assessment" for the analysis of eDNA metabarcoding data generated using the 28S PCR primers. The reference database and training sets were updated in September 2025 to include new sequences of corals collected offshore Puerto Rico.

The paper describing this database expansion is now published in [Molecular Ecology Resources](https://doi.org/10.1111/1755-0998.70130).

"anth_coral_references_20250915.fasta" contains the reference DNA barcodes for anthozoan coral 28S. The header lines include the taxonomy of the sequence and it's identification (e.g. GenBank Accession ID#).

"anth_coral_references_20250915_formatted_for_assignTax.fasta" contains the reference DNA barcodes, but contains only their taxonomy and is formatted as a custom training set for the [RDP naïve Bayesian classifier implemented in DADA2](https://benjjneb.github.io/dada2/training.html).

The RMarkdown file ("Anthozoan_eDNA_metabarcoding_analysis_20250918.Rmd") includes both R and zsh code chunks for the analysis of metabarcoding data generated using the 28S primers.
