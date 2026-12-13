#!/usr/bin/env Rscript
# Small invented examples exercise record-level code without requiring Scopus.
source("R/metrics.R")
source("R/import.R")
source("R/synthesis.R")
tmp <- tempfile()
dir.create(tmp)
demo <- data.frame(Title=c("A","A","B","C","D","E","F","A"),
  Year=c(2016,2016,2018,2020,2014,2025,2018,2023),
  EID=c("a","","b","c","d","e","f","g"),
  DOI=c("https://doi.org/10.demo/A","10.demo/a","","","","","",""),
  "Cited by"=c(9,10,3,1,1,1,1,0),
  "Author(s) ID"=c("1; 2","1; 2","2; 3","4","5","6","7","2; 3"),
  "Document Type"=c(rep("Article",6),"Editorial","Book chapter"),
  "Source title"="Test","Author Keywords"=c("","EEG; EOG; eeg","EOG; EMG","","","","",""),
  References=c("A.; B., title (2011); C., item (2012)","","A.; B., title (2011)","","","","",""),
  check.names=FALSE)
path <- file.path(tmp,"fixture.csv")
write.csv(demo,path,row.names=FALSE)
x <- prepare(path,tmp)
stopifnot(nrow(x)==4,x$cit[1]==9,nzchar(x[["Author Keywords"]][1]),sum(x$Title=="A")==2)
ids <- tokens(x[["Author(s) ID"]])
m <- indicators(annual_table(x),x$cit,lengths(ids))
stopifnot(m["h"]==2,m["g"]==3,m["TC"]==13,m["SA"]==1)
a <- collaboration(ids,x,2,tmp)
stopifnot(a["NCA"]==4,a["links"]==2,a["components"]==2,a["largest_papers"]==3)
k <- metadata(x,tmp)
stopifnot(k["eeg_eog"]==1,k["emg_eog"]==1,k["eeg"]==1)
z <- indicators(annual_table(transform(x,cit=0)),rep(0,4),lengths(ids))
stopifnot(z["h"]==0,z["g"]==0,is.na(z["CCP"]))
demo[3,"Cited by"] <- ""
write.csv(demo,path,row.names=FALSE)
stopifnot(inherits(try(prepare(path,tmp),silent=TRUE),"try-error"))
unlink(tmp,recursive=TRUE)
cat("Synthetic record tests passed.\n")
