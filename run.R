#!/usr/bin/env Rscript
# Run from the repository root. See docs/reproduce.md for input variants.
options(stringsAsFactors=FALSE,warn=1)
for (f in c("metrics","import","synthesis","figures")) source(paste0("R/",f,".R"))
args <- commandArgs(trailingOnly=TRUE)
mode <- if(length(args)) args[1] else "public"
if (!mode %in% c("public","merged","exports","curated")) stop("Choose public, merged, exports or curated")
out <- file.path("output",mode)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
# Track output per run; ephemeral files prevent stale maps from previous runs.
work <- tempfile("run-",tmpdir=out)
dir.create(work)
read_at <- function(dir,key) read.csv(file.path(dir,paste0(key,".csv")),fileEncoding="UTF-8")
if (mode=="public") {
  annual <- read_at("aggregate","annual")
  cites <- expand_hist(read_at("aggregate","citations"))
  teams <- expand_hist(read_at("aggregate","team_sizes"))
  kw <- read_at("aggregate","top_keywords")
  flow <- read_at("aggregate","selection")
  metrics <- indicators(annual,cites,teams)
} else {
  input <- if(length(args)>=2) args[2] else "data"
  files <- if(mode=="curated") {
    if(dir.exists(input)) file.path(input,"curated.csv") else input
  } else if(mode=="merged") {
    if(dir.exists(input)) file.path(input,"Updated_bibliography.csv") else input
  } else if (length(args)>2) args[-1] else {
    file.path(input,paste0(c("Initial_bibliography","56","60","62"),".csv"))
  }
  if(any(!file.exists(files))) stop("Input missing. See docs/reproduce.md: ",paste(files[!file.exists(files)],collapse=", "))
  x <- prepare(files,work)
  if (mode=="curated") {
    source("R/convert.R")
    source("R/bibliometrix_analysis.R")
    analyze_curated(x,work)
  }
  ids <- tokens(x[["Author(s) ID"]])
  if(any(lengths(ids)==0) || any(!grepl("^[0-9]+$",unlist(ids))))
    stop("Check semicolon-separated numeric author IDs. Keep them as text.")
  annual <- annual_table(x)
  cites <- x$cit
  teams <- lengths(ids)
  metrics <- indicators(annual,cites,teams)
  metrics <- c(metrics,collaboration(ids,x,metrics[["h"]],work),metadata(x,work))
  kw <- head(read_at(work,"keywords_all"),10)
  flow <- read_at(work,"selection")
  shortlist <- file.path(dirname(files[1]),"Selected_bibliography_45.csv")
  if(file.exists(shortlist)) {
    s <- dedup(read_export(shortlist))
    matched <- (nzchar(s$EID) & s$EID %in% x$EID) | (nzchar(s$DOI) & s$DOI %in% x$DOI)
    save_table(as_table(c(shortlist=nrow(s),matched=sum(matched))),work,"shortlist")
  }
  appraisal <- read_at("reference","evidence")
  appraisal$in_corpus <- tolower(appraisal$doi) %in% x$DOI
  save_table(appraisal,work,"evidence_check")
}
save_table(annual,work,"annual")
save_table(histogram(cites),work,"citations")
save_table(histogram(teams),work,"team_sizes")
save_table(flow,work,"selection")
save_table(kw,work,"top_keywords")
save_table(as_table(metrics),work,"metrics")
bars(file.path(work,"production.png"),annual$year,annual$papers,
     "Annual publication counts",sprintf("%d publications  /  bars show year of publication",sum(annual$papers)))
bars(file.path(work,"citations.png"),annual$year,annual$citations,
     "Citations by publication year","Cumulative counts at export, grouped by the year the paper appeared")
if(nrow(kw)) bars(file.path(work,"keywords.png"),kw$label,kw$papers,
     "Most frequent author keywords",paste("Papers with keywords:",kw$covered[1],"/  one count per term per paper"),TRUE)
flow_plot(flow,work)
if (mode=="curated") {
  source("R/export_plot_data.R")
  export_plots(work,file.path(work,"plots"))
}
capture.output(sessionInfo(),file=file.path(work,"session.txt"))
expected <- read_at("reference","expected")
if (mode=="curated") {
  changes <- read_at("reference","curated_changes")
  j <- match(changes$metric,expected$metric)
  stopifnot(!anyNA(j))
  save_table(data.frame(metric=changes$metric,original=expected$value[j],
                        observed=unname(metrics[changes$metric])),work,"keyword_changes")
  expected$value[j] <- changes$value
}
actual <- as_table(metrics)
checks <- data.frame(metric=actual$metric,observed=actual$value,
                     expected=expected$value[match(actual$metric,expected$metric)])
for (field in c("papers","citations")) {
  target <- read_at("reference","annual")
  checks <- rbind(checks,data.frame(metric=paste(field,annual$year,sep="_"),
                 observed=annual[[field]],expected=target[[field]][match(annual$year,target$year)]))
}
checks$match <- !is.na(checks$observed) & abs(checks$observed-checks$expected)<1e-7
save_table(checks,work,"checks")
# Only discard files created by the previous successful run in this mode.
if (mode=="curated") dir.create(file.path(out,"plots"),showWarnings=FALSE)
manifest <- file.path(out,"generated.txt")
if(file.exists(manifest)) {
  prior <- readLines(manifest)
  prior <- prior[grepl("^(plots/)?[A-Za-z0-9_-]+\\.(csv|png|txt|rds)$",prior)]
  unlink(file.path(out,prior))
}
made <- list.files(work,recursive=TRUE)
stopifnot(all(file.rename(file.path(work,made),file.path(out,made))))
unlink(work,recursive=TRUE)
writeLines(made,manifest)
cat(sprintf("%s: %d publications, %d citations, h = %d, g = %d\n",mode,metrics["TP"],
            metrics["TC"],metrics["h"],metrics["g"]))
cat(sum(checks$match),"of",nrow(checks),"reference checks match. See",out,"\n")
if(!all(checks$match)) {
  print(checks[!checks$match,])
  if(mode=="public" || Sys.getenv("STRICT")=="1") stop("Snapshot differs")
}
