# 20261210
# Luke McCartin
# McCartinL@si.edu

library(tidyverse)
library(robis)
library(taxize)

blast <- read_delim("./blast_results.txt", delim = "\t", col_names = c("qseqid", "qlen", "sseqid", "slen", "length", "qcovs", "pident", "evalue"))

blastTop <- blast %>%
  filter(qcovs > 0.75) %>%
  group_by(qseqid) %>%
  filter(pident == max(pident))

# let's also get the ncbi taxonomy for these sequences
accessions <- unique(blastTop$sseqid)

ids_df <- data.frame(acc_id = accessions)

# get the genbank ids
ids_df$uid <- as.character(genbank2uid(ids_df$acc_id))

# let's get the ids
taxonomy <- classification(unique(ids_df$uid), db = "ncbi")

taxonomySubset <- list()

for (i in 1:length(taxonomy)) {
  dat <- as.data.frame(taxonomy[[i]])
  dat_filt <- filter(dat, rank %in% c("kingdom", "phylum", "class", "order", "family", "genus", "species"))
  dat_filt$query <- names(taxonomy)[i]
  taxonomySubset[[i]] <- dat_filt
}

# bind these together
taxonomyBound <- bind_rows(taxonomySubset)

taxonomyDistinct <- distinct(taxonomyBound)

# spread the data and export it as a table to save
taxonomyWide <- taxonomyDistinct %>%
  select(name, rank, query) %>%
  spread(key = "rank", value = "name")

# merge back to the BLAST hits
blastTopTax <- blastTop %>%
  left_join(ids_df, by = c("sseqid" = "acc_id")) %>%
  left_join(taxonomyWide, by = c("uid" = "query")) %>%
  select(qseqid, kingdom, phylum, class, order, family, genus, species, sseqid, pident)

# this is the first file to export, the "top hits" with species included
write_csv(blastTopTax, "./blast_top_hits.csv")

# from here, we'll get the shared taxonomy to genus level based on the top hits
blastTopSharedTax <- blastTopTax %>%
  group_by(qseqid) %>%
  summarize(Phylum = if_else(length(unique(phylum)) > 1, NA, phylum[1]),
            Class = if_else(length(unique(class)) > 1, NA, class[1]),
            Order = if_else(length(unique(order)) > 1, NA, order[1]),
            Family = if_else(length(unique(family)) > 1, NA, family[1]),
            Genus = if_else(length(unique(genus)) > 1, NA, genus[1]),
            Species = if_else(length(unique(species)) > 1, NA, species[1]),
            Percent_ident = unique(pident)) %>%
  mutate(Species = str_replace(Species, "\\.", "")) %>%
  mutate(Species = str_replace(Species, "^([A-Z][a-z]+ [a-z]+) .*", "\\1")) %>%
  mutate(Species = if_else(str_detect(Species, "environmental|sp|cf"), NA, Species))

# Flagging records based on the ocean regions in which they occur.

regions <- area()

iho <- regions %>% 
  filter(type == "iho")

# Capture arguments passed from Bash
args <- commandArgs(trailingOnly = TRUE)

# Assign the first argument to your R object
regionOfInterest <- args[1]

# Verify it worked
print(paste("Region of interest is ", regionOfInterest))

# families

families <- unique(blastTopSharedTax$Family)[!is.na(unique(blastTopSharedTax$Family))]

familyOccurence <- list()

for(j in 1:length(families)) {

  check <- checklist(families[j], areaid = filter(iho, name == regionOfInterest)$id)

  if(dim(check)[1] > 0) {

    familyOccurence[[j]] <- data.frame(Family = families[j], familyRegionFlag = paste("Records found in OBIS from ", regionOfInterest))

  } else {

    familyOccurence[[j]] <- data.frame(Family = families[j], familyRegionFlag = paste("NO records found in OBIS from ", regionOfInterest))
    
    }

}

familyOccurenceDf <- bind_rows(familyOccurence)

# genera

genera <- unique(blastTopSharedTax$Genus)[!is.na(unique(blastTopSharedTax$Genus))]

genusOccurence <- list()

for(j in 1:length(genera)) {

  check <- checklist(genera[j], areaid = filter(iho, name == regionOfInterest)$id)

  if(dim(check)[1] > 0) {

    genusOccurence[[j]] <- data.frame(Genus = genera[j], genusRegionFlag = paste("Records found in OBIS from ", regionOfInterest))

  } else {

    genusOccurence[[j]] <- data.frame(Genus = genera[j], genusRegionFlag = paste("NO records found in OBIS from ", regionOfInterest))
    
    }

}

genusOccurenceDf <- bind_rows(genusOccurence)

# species

species <- unique(blastTopSharedTax$Species)[!is.na(unique(blastTopSharedTax$Species))]

speciesOccurence <- list()

for(j in 1:length(species)) {

  check <- checklist(species[j], areaid = filter(iho, name == regionOfInterest)$id)

  if(dim(check)[1] > 0) {

    speciesOccurence[[j]] <- data.frame(Species = species[j], speciesRegionFlag = paste("Records found in OBIS from ", regionOfInterest))

  } else {

    speciesOccurence[[j]] <- data.frame(Species = species[j], speciesRegionFlag = paste("NO records found in OBIS from ", regionOfInterest))
    
  }

}

speciesOccurenceDf <- bind_rows(speciesOccurence)

# now we can merge this with the taxonomic assignments
blastTopSharedTaxRegionFlag <- blastTopSharedTax %>%
  left_join(familyOccurenceDf) %>%
  left_join(genusOccurenceDf) %>%
  left_join(speciesOccurenceDf)

# write this file
write_csv(blastTopSharedTaxRegionFlag, "./BLAST_shared_taxonomy.csv")