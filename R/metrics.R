save_table <- function(x,out,name) {
  write.csv(x,file.path(out,paste0(name,".csv")),row.names=FALSE,fileEncoding="UTF-8")
}
as_table <- function(x) data.frame(metric=names(x),value=unname(x))
tokens <- function(v) lapply(strsplit(v,";",fixed=TRUE),function(z){
  z <- trimws(z)
  unique(z[nzchar(z)])
})
frequency <- function(items) {
  a <- table(unlist(items))
  if (!length(a)) return(data.frame(label=character(),papers=integer()))
  y <- data.frame(label=names(a),papers=as.integer(a))
  y[order(-y$papers,y$label,method="radix"),,drop=FALSE]
}
histogram <- function(x) {
  a <- table(x)
  data.frame(value=as.numeric(names(a)),papers=as.integer(a))
}
expand_hist <- function(d) rep(d$value,d$papers)
pct <- function(x,n) if (n>0) round(100*x/n,2) else NA_real_

# Both the public and the private runs call this function.
indicators <- function(annual,cites,teams) {
  n <- sum(annual$papers)
  tc <- sum(cites)
  stopifnot(n>0,n==length(cites),n==length(teams),tc==sum(annual$citations),
            all(teams>=1),all(cites>=0))
  ranks <- seq_len(n)
  s <- sort(cites,decreasing=TRUE)
  h <- max(c(0,ranks[s>=ranks]))
  g <- max(c(0,ranks[cumsum(s)>=ranks^2]))
  nc <- sum(s>0)
  top <- sum(head(s,10))
  years <- sum(annual$papers>0)
  c(TP=n,SA=sum(teams==1),CA=sum(teams>1),CA_pct=pct(sum(teams>1),n),
    NAY=years,PAY=round(n/years,2),appearances=sum(teams),
    TC=tc,AC=round(mean(s),2),median=median(s),top10=top,top10_pct=pct(top,tc),
    CI=round(mean(teams),2),CC=round(1-mean(1/teams),4),
    NCP=nc,uncited=n-nc,PCP=pct(nc,n),CCP=if(nc) round(tc/nc,2) else NA_real_,
    h=h,g=g,i10=sum(s>=10),i100=sum(s>=100),i200=sum(s>=200),
    early=sum(annual$papers[annual$year<=2019]),late=sum(annual$papers[annual$year>=2020]))
}

annual_table <- function(x) {
  a <- data.frame(year=2015:2024)
  a$papers <- vapply(a$year,function(y) sum(x$year==y),integer(1))
  a$citations <- vapply(a$year,function(y) sum(x$cit[x$year==y]),numeric(1))
  a
}

# One row per linked pair and a weight equal to its number of shared papers.
edges <- function(items) {
  keys <- unlist(lapply(items,function(z) {
    if (length(z)<2) return(NULL)
    p <- combn(sort(enc2utf8(unique(z)),method="radix"),2)
    paste(p[1,],p[2,],sep="\t")
  }))
  if (!length(keys)) return(data.frame(from=character(),to=character(),weight=integer()))
  a <- table(keys)
  data.frame(from=sub("\t.*","",names(a)),to=sub("^[^\t]*\t","",names(a)),weight=as.integer(a))
}

collaboration <- function(ids,x,h,out) {
  people <- unique(unlist(ids))
  counts <- lengths(ids)
  pairs <- edges(ids)
  save_table(pairs,out,"coauthorship")
  group <- seq_along(people)
  for (team in ids) {
    components <- group[match(team,people)]
    group[group %in% components] <- min(components)
  }
  member <- match(unlist(ids),people)
  paper <- rep(seq_len(nrow(x)),counts)
  component <- match(group,unique(group))
  profile <- data.frame(component=sort(unique(component)),authors=tabulate(component),
                        papers=tabulate(component[match(vapply(ids,"[","",1),people)]))
  profile <- profile[order(-profile$authors,-profile$papers),]
  save_table(profile,out,"components")
  author <- data.frame(id=people,component=component, papers=tabulate(member),
                       credit=as.numeric(rowsum(x$cit[paper],member,reorder=TRUE)))
  # Resolve names by embedded ID, avoiding positional assumptions.
  labels <- trimws(unlist(strsplit(x[["Author full names"]],";",fixed=TRUE)))
  label_ids <- sub("^.*\\(([0-9]+)\\)$","\\1",labels)
  author$name <- sub(" \\([0-9]+\\)$","",labels[match(people,label_ids)])
  author <- author[order(-author$papers,-author$credit,author$id),]
  save_table(author,out,"authors")
  idx <- order(-x$cit,x$EID,x$DOI,method="radix")
  save_table(x[idx,c("Title","Year","DOI","Cited by")],out,"ranked_papers")
  c(NCA=length(people),h_authors=length(unique(unlist(ids[idx[seq_len(h)]]))),
    i10_authors=length(unique(unlist(ids[x$cit>=10]))),links=nrow(pairs),
    components=nrow(profile),isolates=sum(profile$authors==1),
    largest_authors=profile$authors[1],largest_papers=profile$papers[1])
}
