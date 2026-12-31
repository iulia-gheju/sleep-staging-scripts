# Only aggregate display data go to the optional public plot pack.
export_plots <- function(input, dest) {
  dir.create(dest,recursive=TRUE,showWarnings=FALSE)
  read <- function(name) read.csv(file.path(input,paste0(name,".csv")),
     fileEncoding="UTF-8",check.names=FALSE,na.strings=NULL)
  emit <- function(name,d) {
    # Never allow raw TeX control sequences in data read by pgfplotstable.
    for (col in names(d)[vapply(d,is.character,logical(1))]) {
      v <- gsub("&","and",d[[col]],fixed=TRUE)
      v <- trimws(gsub("[[:space:]]+"," ",v))
      if (any(grepl(if(name=="metrics") "[^[:alnum:]_]" else "[^[:alnum:] .,:()/'’-]",v))) stop("Review plot labels: ",name)
      d[[col]] <- v
    }
    write.table(d,file.path(dest,paste0(name,".csv")),sep=";",quote=FALSE,
                fileEncoding="UTF-8",row.names=FALSE)
  }
  emit("annual",read("annual"))
  for (k in c("top_keywords","index_keywords","countries_observed","sources",
              "authors","document_types","selected_institutions")) {
    d <- head(read(k),6)
    labels <- if(k=="authors") d$name else d$label
    if(any(!nzchar(labels))) stop("Missing label for ",k)
    emit(k,data.frame(label=labels,papers=d$papers))
  }
  m <- read("metrics")
  keep <- c("TP","TC","AC","median","h","sources","NCA","links","author_keywords","terms",
            "eeg","eog","emg","eeg_eog","eeg_emg","emg_eog","affiliations","index_keywords")
  emit("metrics",m[match(keep,m$metric),])
  themes <- read("themes_all")
  emit("themes",data.frame(label=themes$name,central=themes$rcentrality,
                            density=themes$rdensity,terms=themes$n))
  links <- read("theme_links")
  # Only plot connected themes. IDs refer to the displayed order within a period.
  for (side in c("early","late")) {
    labs <- sort(unique(links[[paste0("theme_",side)]]),method="radix")
    emit(side,data.frame(label=labs))
    links[[side]] <- match(links[[paste0("theme_",side)]],labs)
  }
  emit("links",links[c("early","late","shared")])
}
