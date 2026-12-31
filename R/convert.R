# Scopus metadata, serialized with two-character field tags for the WoS
# plaintext parser. This does not turn the source into a Web of Science search.
write_tagged <- function(x, path) {
  key <- ifelse(nzchar(x$EID), x$EID, paste0("doi:", x$DOI))
  if (anyDuplicated(toupper(key))) stop("Record identifiers must be unique")
  get <- function(name) if (name %in% names(x)) x[[name]] else rep("", nrow(x))
  tags <- data.frame(PT=ifelse(tolower(x[["Document Type"]])=="book chapter","B","J"),
    AU=get("Authors"), AF=sub_ids(get("Author full names")), TI=x$Title,
    SO=x[["Source title"]], DT=x[["Document Type"]], LA=get("Language of Original Document"),
    DE=get("Author Keywords"), ID=get("Index Keywords"), AB=get("Abstract"),
    C1=get("Affiliations"), RP=get("Correspondence Address"), CR=get("References"),
    PY=x$Year, TC=x[["Cited by"]], DI=x$DOI, VL=get("Volume"), IS=get("Issue"),
    BP=get("Page start"), EP=get("Page end"), UT=key, stringsAsFactors=FALSE)
  if (any(vapply(tags[c("TI","AU","SO","PY","TC")],function(v)
    any(is.na(v) | !nzchar(trimws(v))), logical(1)))) stop("Incomplete core metadata")
  lines <- lapply(seq_len(nrow(tags)), function(i) {
    vals <- trimws(gsub("[\r\n\t]+"," ",as.character(unlist(tags[i,],use.names=FALSE))))
    keep <- !is.na(vals) & nzchar(vals)
    c(paste(names(tags)[keep],vals[keep]),"ER","")
  })
  writeLines(enc2utf8(c("FN Scopus via OpenRefine","VR 1.0",unlist(lines),"EF")),
             path,useBytes=TRUE)
  invisible(key)
}
sub_ids <- function(a) gsub(" *\\([0-9]+\\)(?=;|$)","",a,perl=TRUE)

import_tagged <- function(x, path) {
  keys <- write_tagged(x,path)
  m <- bibliometrix::convert2df(file=path,dbsource="wos",format="plaintext",
                              remove.duplicates=FALSE)
  pos <- match(toupper(keys),toupper(m$UT))
  if (nrow(m)!=nrow(x) || anyNA(pos) || anyDuplicated(pos))
    stop("Identifier mismatch after plaintext conversion")
  m <- m[pos,,drop=FALSE]
  stopifnot(all(m$PY == x$year),all(m$TC == x$cit))
  # Restore Scopus metadata that the WoS parser would otherwise reinterpret.
  m$DB <- "SCOPUS"
  m$UT <- keys
  m$AU_ID <- x[["Author(s) ID"]]
  m$C1 <- x$Affiliations
  m$DI <- x$DOI
  m$AF <- sub_ids(x[["Author full names"]])
  m$CR <- vapply(strsplit(x$References,"(?<=\\));[[:space:]]+",perl=TRUE),
    function(z) paste(gsub(";",",",z,fixed=TRUE),collapse=";"),character(1))
  for (tag in c("DE","ID")) {
    col <- if (tag=="DE") "Author Keywords" else "Index Keywords"
    m[[tag]] <- vapply(tokens(toupper(x[[col]])),paste,character(1),collapse=";")
  }
  m
}
