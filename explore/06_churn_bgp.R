suppressMessages({devtools::load_all("../../BGPhazard", quiet=TRUE); library(survival)})
data(wa_churn, package="modeldata"); x <- wa_churn; d <- data.frame(t=x$tenure, e=as.integer(x$churn=="Yes")); d <- d[d$t>0,]
utao <- c(0,1,2,3,6,12,24,36,48,60,72)
set.seed(1); f <- suppressWarnings(suppressMessages(GaMRes(d$t, d$e, type.t=2, utao=utao, type.c=1, iterations=3000, printtime=FALSE)))
s <- tibble::deframe(LambdaSumm(f,0.95)); print(as.data.frame(s$SUM.h))
w <- survreg(Surv(t,e)~1,d,dist="weibull"); sc<-exp(coef(w)); k<-1/w$scale
Sw <- function(t) exp(-(t/sc)^k); km <- summary(survfit(Surv(t,e)~1,d), times=c(3,6,12,24,48,72))
S <- s$SUM.S
Sb <- function(t) S$`S^(t)`[which.min(abs(S$t-t))]
print(data.frame(t=c(3,6,12,24,48,72), KM=km$surv, Weibull=Sw(c(3,6,12,24,48,72)), BGP=sapply(c(3,6,12,24,48,72),Sb)))
hw <- function(t)(k/sc)*(t/sc)^(k-1); print(data.frame(mid=c(.5,1.5,2.5,4.5,9), weib=hw(c(.5,1.5,2.5,4.5,9))))
print(range(S$t))
