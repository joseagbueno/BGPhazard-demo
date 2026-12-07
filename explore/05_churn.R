options(repos=c(CRAN="https://cloud.r-project.org"))
if(!requireNamespace("modeldata",quietly=TRUE)) install.packages("modeldata",lib=Sys.getenv("R_LIBS_USER"),type="binary",quiet=TRUE)
suppressMessages({library(survival)}); data(wa_churn, package="modeldata")
x <- wa_churn; str(x[,c("tenure","churn","contract","monthly_charges")]); 
d <- data.frame(t=x$tenure, e=as.integer(x$churn=="Yes")); d <- d[d$t>0,]
cat("n",nrow(d),"events",sum(d$e),"max t",max(d$t),"\n")
# monthly empirical hazard
h <- sapply(1:72, function(m){ r<-sum(d$t>=m); e<-sum(d$t==m & d$e==1); e/r}); print(round(h[c(1:12,24,36,48,60,72)],3))
w <- survreg(Surv(t,e)~1,d,dist="weibull"); cat("weibull shape",1/w$scale,"\n")
print(table(x$contract))
