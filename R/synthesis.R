# Binary incidence: each item contributes at most once to a paper.
incidence <- function(items,labels) {
  m <- matrix(0L,length(items),length(labels),dimnames=list(NULL,labels))
  for (i in seq_along(items)) m[i,intersect(items[[i]],labels)] <- 1L
  m
}

# Exploratory, deterministic alternative to the original GUI cluster plots.
themes <- function(items,cutoff=2L) {
  f <- frequency(items)
  labels <- head(f$label[f$papers>=cutoff],40)
  if (length(labels)<2) return(NULL)
  mat <- incidence(items,labels)
  co <- crossprod(mat)
  sim <- co/sqrt(outer(diag(co),diag(co)))
  hc <- hclust(as.dist(pmax(1-sim,0)),method="average")
  cl <- cutree(hc,k=min(5L,ceiling(length(labels)/2)))
  do.call(rbind,lapply(split(seq_along(labels),cl),function(i) {
    within <- sim[i,i,drop=FALSE]
    data.frame(cluster=unname(cl[i[1]]),term=labels[i],papers=diag(co)[i],
               internal=if(length(i)>1) mean(within[upper.tri(within)]) else NA_real_,
               external=if(length(i)<length(labels)) mean(sim[i,-i,drop=FALSE]) else NA_real_)
  }))
}

map_keywords <- function(terms,year,out) {
  groups <- list(early=year<=2019,late=year>=2020,all=rep(TRUE,length(year)))
  by_period <- lapply(groups,function(use) {
    f <- frequency(terms[use])
    f$covered <- rep(sum(lengths(terms[use])>0),nrow(f))
    f$share_pct <- round(100*f$papers/f$covered,2)
    f
  })
  for (g in names(groups)) save_table(by_period[[g]],out,paste0("keywords_",g))
  save_table(edges(terms),out,"keyword_pairs")
  for (threshold in c(2,3,5)) {
    sets <- lapply(groups,function(mask) themes(terms[mask],threshold))
    for (g in names(sets)) if (!is.null(sets[[g]]))
      save_table(sets[[g]],out,paste("clusters",g,threshold,sep="_"))
    if (!is.null(sets$early) && !is.null(sets$late)) {
      shifts <- merge(sets$early[c("term","cluster")],sets$late[c("term","cluster")],
                      by="term",suffixes=c("_early","_late"))
      save_table(shifts,out,paste0("shared_terms_",threshold))
    }
  }
}

reference_networks <- function(strings,out) {
  # Do not split at semicolons separating authors within a single citation.
  refs <- lapply(strsplit(tolower(strings),"(?<=\\));[[:space:]]+",perl=TRUE),function(v) {
    v <- trimws(gsub("[[:space:]]+"," ",v))
    unique(v[nzchar(v)])
  })
  f <- frequency(refs)
  save_table(f,out,"cited_reference_counts")
  shared <- f$label[f$papers>=2]
  mat <- incidence(refs,shared)
  if (length(shared)) {
    coupled <- tcrossprod(mat)
    k <- which(upper.tri(coupled) & coupled>0,arr.ind=TRUE)
    save_table(data.frame(row_a=k[,1],row_b=k[,2],shared=coupled[k]),out,"coupling")
    codes <- lapply(refs,function(v) as.character(match(intersect(v,shared),shared)))
    save_table(edges(codes),out,"cocitation")
  }
}

metadata <- function(x,out) {
  k <- tokens(tolower(x[["Author Keywords"]]))
  aff <- tokens(x$Affiliations)
  countries <- lapply(aff,function(v) unique(trimws(sub("^.*,","",v))))
  save_table(frequency(countries),out,"countries_observed")
  save_table(frequency(aff),out,"affiliation_strings")
  save_table(frequency(tokens(tolower(x[["Index Keywords"]]))),out,"index_keywords")
  save_table(frequency(x[["Source title"]]),out,"sources")
  save_table(frequency(x[["Document Type"]]),out,"document_types")
  map_keywords(k,x$year,out)
  reference_networks(x$References,out)
  has <- function(term) vapply(k,function(z) term %in% z,logical(1))
  c(sources=length(unique(x[["Source title"]][nzchar(x[["Source title"]])])),
    articles=sum(tolower(x[["Document Type"]])=="article"),
    conferences=sum(tolower(x[["Document Type"]])=="conference paper"),
    chapters=sum(tolower(x[["Document Type"]])=="book chapter"),
    affiliations=sum(lengths(aff)>0),language_known=sum(nzchar(x[["Language of Original Document"]])),
    author_keywords=sum(lengths(k)>0),terms=length(unique(unlist(k))),
    index_keywords=sum(nzchar(x[["Index Keywords"]])),doi=sum(nzchar(x$DOI)),
    references=sum(nzchar(x$References)),eeg=sum(has("eeg")),eog=sum(has("eog")),emg=sum(has("emg")),
    eeg_eog=sum(has("eeg") & has("eog")),eeg_emg=sum(has("eeg") & has("emg")),
    emg_eog=sum(has("emg") & has("eog")))
}
