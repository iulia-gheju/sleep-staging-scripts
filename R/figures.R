# All graphics use base R. No GUI or network is required.
bars <- function(path,labels,values,title,note,horizontal=FALSE) {
  png(path,width=1580,height=940,res=160)
  on.exit(dev.off())
  par(mar=c(3,if(horizontal) 13 else 3,5,3),family="sans",fg="#19364a",
      col.axis="#19364a",las=1,mgp=c(2,.6,0))
  pal <- ifelse(values==max(values),"#087f75","#37648d")
  lim <- c(0,1.18*max(1,values))
  if (horizontal) {
    y <- barplot(rev(values),names.arg=rev(labels),col=rev(pal),border=NA,horiz=TRUE,
                 xlim=lim,axes=FALSE,cex.names=.78)
    text(rev(values),y,rev(values),pos=4,cex=.85)
  } else {
    y <- barplot(values,names.arg=labels,col=pal,border=NA,ylim=lim,axes=FALSE,cex.names=.9)
    text(y,values,values,pos=3,cex=.95)
  }
  mtext(title,side=3,line=2.3,adj=0,font=2,cex=1.28,col="#102d42")
  mtext(note,side=3,line=.6,adj=0,cex=.84,col="#415b6e")
}

flow_plot <- function(flow,out) {
  f <- setNames(flow$value,flow$metric)
  png(file.path(out,"selection.png"),width=1550,height=1010,res=155)
  on.exit(dev.off())
  par(mar=rep(0,4),family="sans")
  plot.new(); plot.window(c(0,10),c(0,7),xaxs="i",yaxs="i")
  text(.45,6.52,"Selection of publications",adj=0,cex=1.45,font=2,col="#132f49")
  text(.45,6.08,"Record counts for this run  /  Scopus  /  2015-2024",adj=0,col="#466374")
  box <- function(x,y,w,label,shade="#e6eff6",ink="#19364a") {
    rect(x,y-.56,x+w,y+.56,col=shade,border=NA)
    text(x+w/2,y,label,col=ink,cex=.96,font=2)
  }
  box(.45,4.96,4.3,paste("Input rows:",f["input"]))
  box(.45,3.10,4.3,paste("Distinct records:",f["distinct"]))
  box(.45,1.24,4.3,paste("Included:",f["included"]),"#087f75","white")
  box(5.5,4.96,4.05,paste("Repeated rows:",f["duplicates"]),"#f9eee2")
  box(5.5,3.10,4.05,sprintf("Before 2015: %d  /  After 2024: %d\nType or language: %d",
        f["before"],f["after"],f["type_or_language"]),"#f9eee2")
  arrows(c(2.6,2.6,4.75,4.75),c(4.4,2.54,4.96,3.1),c(2.6,2.6,5.48,5.48),
         c(3.69,1.83,4.96,3.1),length=.09,col="#476675",lwd=1.5)
  text(.45,.3,"Bibliometric selection only. The reading shortlist is a separate step.",adj=0,cex=.85)
}
