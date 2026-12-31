source("R/convert.R")
source("R/metrics.R")
x <- data.frame(EID=c("2-s2.0-1","2-s2.0-2","2-s2.0-3",""), DOI=paste0("10.0000/demo",1:4),
  Title=c("First\nER\nPT false start","Second","Third","Fourth"),
  Authors=c("Test A.; Doe B.","Doe B.","Doe B.; Lee C.","Test A."),
  "Author full names"=c("Test, A. (001); Doe, B. (002)","Doe, B. (002)",
    "Doe, B. (002); Lee, C. (003)","Test, A. (001)"),
  "Author(s) ID"=c("001;002","002","002;003","001"),
  "Source title"="Example Journal","Document Type"="Article",
  "Author Keywords"=c("EEG; EOG","EEG; EMG","EOG; EMG","EEG; EMG"),
  "Index Keywords"="Sleep; staging",Affiliations="Example University, London, England",
  References="Smith A.; Doe B., Example (2010); Lee C., Another example (2011)",
  Year=c("2016","2017","2020","2021"),"Cited by"=c("3","0","4","5"),
  check.names=FALSE)
x$year <- as.integer(x$Year)
x$cit <- as.numeric(x[["Cited by"]])
path <- tempfile(fileext=".txt")
write_tagged(x,path)
stopifnot(sum(startsWith(readLines(path),"PT "))==4,
          inherits(try(write_tagged(rbind(x,x),path),silent=TRUE),"try-error"))
if (requireNamespace("bibliometrix",quietly=TRUE)) {
  m <- import_tagged(x,path)
  stopifnot(nrow(m)==4, sum(m$TC)==12, m$AU_ID[1]=="001;002",
            m$UT[4]=="doi:10.0000/demo4", m$DE[1]=="EEG;EOG",
            lengths(tokens(m$CR))[1]==2)
  a <- bibliometrix::biblioAnalysis(m, sep=";")
  stopifnot(a$Articles==4)
  print(packageVersion("bibliometrix"))
} else if (Sys.getenv("REQUIRE_BIBLIOMETRIX")=="true") stop("Install bibliometrix")
unlink(path)
