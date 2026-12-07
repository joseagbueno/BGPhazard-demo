suppressMessages(devtools::load_all("../../BGPhazard", quiet = TRUE))
for (d in c("gehan","BMTKleinbook","KIDNEY","leukemiaFZ","psych","crm3")) {
  data(list = d); x <- get(d)
  cat("\n==", d, "==", nrow(x), "rows\n"); str(x, give.attr = FALSE, vec.len = 3)
}
