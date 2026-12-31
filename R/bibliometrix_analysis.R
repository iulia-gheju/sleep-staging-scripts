# Record-level extension. Never run this on the public histograms.
analyze_curated <- function(x,out) {
  if (!requireNamespace("bibliometrix",quietly=TRUE))
    stop("Install bibliometrix first; see docs/curated.md")
  m <- import_tagged(x,file.path(out,"records.txt"))
  a <- bibliometrix::biblioAnalysis(m,sep=";")
  stopifnot(a$Articles==nrow(x))
  saveRDS(m,file.path(out,"bibliometrix.rds"))
  saveRDS(a,file.path(out,"analysis.rds"))
  save_table(data.frame(records=a$Articles,citations=sum(m$TC),
                       author_keywords=sum(nzchar(m$DE)),index_keywords=sum(nzchar(m$ID)),
                       bibliometrix=as.character(packageVersion("bibliometrix"))),out,"conversion")
  # Count each extracted institution once per publication. These are parser
  # labels, not manually reconciled institution identifiers.
  inst <- m$AU_UN
  inst[is.na(inst) | !nzchar(x$Affiliations)] <- ""
  institutions <- frequency(tokens(inst))
  save_table(institutions[!institutions$label %in% c("NA","NOTREPORTED"),],out,"institutions")
  # Resolve a small, explicit subset against full affiliations, not department labels.
  aliases <- c("IITRAM"="(IITRAM)", "Asia University"=", Asia University,",
    "Pandit Deendayal Energy University"="Pandit Deendayal Energy University",
    "Fudan University"="Fudan University", "Ngee Ann Polytechnic"="Ngee Ann Polytechnic",
    "Cardiff University"="Cardiff University")
  counts <- vapply(aliases,function(s) sum(grepl(s,x$Affiliations,fixed=TRUE)),integer(1))
  counts <- sort(counts,decreasing=TRUE)
  save_table(data.frame(label=names(counts),papers=unname(counts)),out,"selected_institutions")
  set.seed(1234)
  for (spec in list(c("co-occurrences","author_keywords"),c("collaboration","authors"),
                    c("co-citation","references"),c("coupling","references"))) {
    mat <- bibliometrix::biblioNetwork(m,analysis=spec[1],network=spec[2],sep=";")
    saveRDS(mat,file.path(out,paste0("network_",spec[1],".rds")))
  }
  slices <- list(all=rep(TRUE,nrow(m)),early=m$PY<=2019,late=m$PY>=2020)
  members <- list()
  for (period in names(slices)) {
    tm <- bibliometrix::thematicMap(m[slices[[period]],,drop=FALSE],
         field="DE",n=40,minfreq=2,cluster="louvain",seed=1234)
    if (is.null(tm$clusters) || !nrow(tm$clusters)) stop("No thematic map for ",period)
    save_table(tm$clusters,out,paste0("themes_",period))
    members[[period]] <- data.frame(term=tolower(trimws(tm$words$Words)),
                                    theme=tm$words$Cluster_Label)
    save_table(members[[period]],out,paste0("members_",period))
  }
  joined <- merge(members$early,members$late,by="term",suffixes=c("_early","_late"))
  save_table(joined,out,"theme_overlap")
  if (!nrow(joined)) stop("No shared terms across the two periods")
  links <- aggregate(list(shared=joined$term),by=joined[c("theme_early","theme_late")],FUN=length)
  save_table(links,out,"theme_links")
}
