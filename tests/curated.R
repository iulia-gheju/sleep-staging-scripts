# Optional private validation: Rscript --vanilla tests/curated.R before.csv after.csv
source("R/import.R")
source("R/metrics.R")
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2L)
original <- read_export(args[1])
clean <- read_export(args[2])
key <- function(x) ifelse(nzchar(x$EID),x$EID,paste0("doi:",x$DOI))
stopifnot(!anyDuplicated(key(original)), !anyDuplicated(key(clean)),
          setequal(key(original),key(clean)))
clean <- clean[match(key(original),key(clean)),]
for (col in c("DOI","Year","Title","Author(s) ID","Cited by","Document Type",
              "Language of Original Document","References")) {
  if(!identical(original[[col]],clean[[col]])) stop("Unexpected change to ",col)
}
for (col in c("Authors","Author full names","Affiliations","Author Keywords","Index Keywords")) {
  stopifnot(all(nzchar(original[[col]])==nzchar(clean[[col]])))
  cat(col,":",sum(original[[col]]!=clean[[col]]),"changed rows after trimming\n")
}
eligible <- prepare(args[2],tempdir())
out <- "output/curated"
m <- readRDS(file.path(out,"bibliometrix.rds"))
stopifnot(identical(m$UT,key(eligible)), all(m$PY==eligible$year),
          all(m$TC==eligible$cit), all(m$AU_ID==eligible[["Author(s) ID"]]))
for (which in c("co-occurrences","co-citation","collaboration","coupling")) {
  mat <- readRDS(file.path(out,paste0("network_",which,".rds")))
  stopifnot(nrow(mat)>1,nrow(mat)==ncol(mat))
}
files <- list.files("aggregate/plots",pattern="\\.csv$")
for (f in files) {
  read <- function(folder) read.csv(file.path(folder,f),sep=";",fileEncoding="UTF-8")
  if (!isTRUE(all.equal(read("aggregate/plots"),read(file.path(out,"plots")))))
    stop("Plot snapshot changed: ",f)
}
cat(length(files),"plot tables match. Identifiers, citation totals and networks checked.\n")
