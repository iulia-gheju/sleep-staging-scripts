# Read Scopus CSV as text, including identifiers with leading zeroes.
read_export <- function(path) {
  d <- read.csv(path, sep=if (tolower(tools::file_ext(path))=="tsv") "\t" else ",",
                check.names=FALSE, colClasses="character", na.strings=NULL,
                fileEncoding="UTF-8", fill=FALSE, comment.char="")
  names(d)[1] <- sub("^\ufeff", "", names(d)[1])
  if (names(d)[1] == "fg") names(d)[1] <- "Authors"
  required <- c("Title", "Year", "Cited by", "Author(s) ID", "Document Type", "Source title")
  missing <- setdiff(required, names(d))
  if (length(missing) || !any(c("EID","DOI") %in% names(d)))
    stop("Check Scopus headers and EID/DOI in ", basename(path),
         ". Missing: ", paste(missing,collapse=", "))
  if (anyDuplicated(names(d))) stop("Duplicate headers: ", basename(path))
  for (field in c("EID","DOI","Author full names","Author Keywords","Index Keywords",
                  "Affiliations","References","Language of Original Document"))
    if (!field %in% names(d)) d[[field]] <- ""
  d[] <- lapply(d, trimws)
  d$DOI <- sub("^(https?://(dx\\.)?doi.org/|doi: *)","",tolower(d$DOI))
  if (any(!nzchar(d$EID) & !nzchar(d$DOI))) stop("Review records missing both identifiers")
  if (any(!grepl("^[0-9]{4}$",d$Year))) stop("Missing or invalid year")
  d
}

# Link by either identifier, including transitive matches. Never collapse by title.
dedup <- function(d) {
  group <- seq_len(nrow(d))
  for (v in list(d$EID,d$DOI)) {
    for (i in which(nzchar(v) & duplicated(v))) {
      a <- group[i]; b <- group[match(v[i], v)]
      group[group %in% c(a,b)] <- min(a,b)
    }
  }
  keep <- unique(group)
  out <- d[keep,,drop=FALSE]
  for (j in seq_along(keep)) {
    rows <- which(group==keep[j])
    if (length(rows)<2) next
    if (length(unique(d$Year[rows]))>1) stop("Different years for matched identifiers; review manually")
    for (key in names(d)[!nzchar(unlist(out[j,],use.names=FALSE))]) {
      vals <- d[[key]][rows]
      if (any(nzchar(vals))) out[[key]][j] <- vals[which(nzchar(vals))[1]]
    }
  }
  out
}

prepare <- function(files, out) {
  parts <- lapply(files, read_export)
  fields <- Reduce(union,lapply(parts,names))
  raw <- do.call(rbind,lapply(parts,function(d) {
    for (k in setdiff(fields,names(d))) d[[k]] <- ""
    d[fields]
  }))
  write.csv(data.frame(input=basename(files),rows=vapply(parts,nrow,integer(1)),
                       md5=unname(tools::md5sum(files))),file.path(out,"inputs.csv"),row.names=FALSE)
  m <- dedup(raw)
  title <- tolower(gsub("[[:space:]]+"," ",m$Title))
  review <- duplicated(title) | duplicated(title,fromLast=TRUE)
  write.csv(m[review,c("Title","Year","EID","DOI")],file.path(out,"title_review.csv"),row.names=FALSE)
  p <- m[m$Year >= "2015" & m$Year <= "2024",]
  ok <- tolower(p[["Document Type"]]) %in% c("article","book chapter","conference paper")
  lang <- tolower(p[["Language of Original Document"]])
  x <- p[ok & lang %in% c("","english"),]
  if (!nrow(x)) stop("No eligible records")
  if (any(!grepl("^[0-9]+$",x[["Cited by"]]))) stop("Missing/invalid citation count; verify before use")
  if (any(!nzchar(x[["Author(s) ID"]]))) stop("Missing author IDs")
  x$cit <- as.numeric(x[["Cited by"]])
  x$year <- as.integer(x$Year)
  flow <- c(input=nrow(raw),duplicates=nrow(raw)-nrow(m),distinct=nrow(m),
            before=sum(m$Year<"2015"),after=sum(m$Year>"2024"),
            type_or_language=nrow(p)-nrow(x),included=nrow(x))
  save_table(as_table(flow),out,"selection")
  write.csv(x[c("EID","DOI","Year")],file.path(out,"eligible.csv"),row.names=FALSE)
  x
}
