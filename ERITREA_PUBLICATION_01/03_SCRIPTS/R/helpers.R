# helpers.R — shared definitions used by several scripts (source() this file)

# Taxonomic groups used throughout the paper (GBIF backbone classification)
assign_group <- function(dt) {
  dt[, group := data.table::fcase(
    class == "Aves", "Birds",
    class == "Mammalia", "Mammals",
    class %in% c("Reptilia", "Squamata", "Testudines", "Crocodylia"), "Reptiles",
    class == "Amphibia", "Amphibians",
    class %in% c("Actinopterygii", "Teleostei", "Elasmobranchii", "Chondrichthyes", "Holocephali"), "Fishes",
    class == "Insecta", "Insects",
    phylum == "Arthropoda", "Other arthropods",
    phylum == "Mollusca", "Molluscs",
    phylum == "Tracheophyta", "Vascular plants",
    kingdom == "Plantae", "Algae & bryophytes",
    kingdom == "Fungi", "Fungi",
    default = "Other animals")]
  dt
}
group_order <- c("Birds", "Vascular plants", "Insects", "Molluscs", "Fishes", "Mammals",
                 "Reptiles", "Amphibians", "Other arthropods", "Other animals",
                 "Algae & bryophytes", "Fungi")
