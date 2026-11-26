FROM rocker/tidyverse:4.5.3@sha256:595cc85b8e8a59a23e224a241ea4289bf607d8e0d15e5a91490da684b7fdeacc

WORKDIR /project
ENV TZ=Etc/UTC

# Fail at image construction if an expected build dependency is absent.
RUN command -v make && command -v pandoc && \
    Rscript --vanilla -e 'p <- c("ggplot2", "knitr", "rmarkdown", "digest", "jsonlite"); stopifnot(all(vapply(p, requireNamespace, logical(1), quietly=TRUE)))'

# Generated outputs are excluded so the image must compute them from source.
COPY . /project
CMD ["make", "all", "check"]
