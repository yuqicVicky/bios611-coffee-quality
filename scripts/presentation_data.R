source("scripts/common.R")
require_packages("jsonlite")
out <- commandArgs(trailingOnly=TRUE)[1]
d <- readRDS("data/coffee.rds")$data
s <- readRDS("results/descriptive.rds")
m <- readRDS("results/model.rds")
p <- readRDS("results/pca.rds")
origins <- s$country[s$country$n >= 5, ]
origins <- origins[order(origins$median), ]
terms <- c("altitude_500", "log_defects", "variety_groupGesha", "processingNatural", "processingHoney")
labels <- c("Altitude: +500 reported units", "Two Category 2 defects vs none", "Gesha vs Caturra", "Natural vs washed", "Honey vs washed")
k <- c(1,log(3),1,1,1)
co <- m$coefficients[match(terms,m$coefficients$term), ]
co[,c("estimate","std_error","lower","upper")] <- co[,c("estimate","std_error","lower","upper")]*k
co$label <- labels
colors <- c(Bourbon="#8A619A",Catimor="#477BA3",Catuai="#A28B37",Caturra="#3F8F83",Gesha="#B75942",Typica="#C68843", "Other known varieties"="#A2A5A2", "Unknown / missing"="#CCCCCC")
pg <- ifelse(is.na(p$scores$variety_group),"Unknown / missing",p$scores$variety_group)
obj <- list(
  source_sha256=raw_sha256, n=nrow(d), n_model=nobs(m$fit), n_altitude=s$altitude_plot_n,
  n_origins=length(unique(d$country)), score=s$overall,
  origins=origins,
  origin_series=lapply(origins$group,function(g)list(name=g,values=d$total_points[d$country==g])),
  altitude_series=lapply(process_levels,function(g){z<-d[!is.na(d$processing)&d$processing==g&!is.na(d$altitude),];list(name=g,n=nrow(z),x=unname(z$altitude),y=unname(z$total_points),color=unname(palette_process[g]))}),
  coefficients=co, sensitivity=m$sensitivity, diagnostics=m$diagnostic_summary,
  pca_variance=unname(p$variance), pca_loadings=p$loadings,
  pca_series=lapply(names(colors),function(g){z<-p$scores[pg==g,];list(name=g,x=unname(z$PC1),y=unname(z$PC2),color=unname(colors[g]))})
)
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
jsonlite::write_json(obj,out,auto_unbox=TRUE,pretty=TRUE,digits=15,na="null",dataframe="rows")
