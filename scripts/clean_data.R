source("scripts/common.R")
require_packages("digest")
out <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(out)) stop("Usage: Rscript scripts/clean_data.R data/coffee.rds")
hash <- digest::digest(file = raw_file, algo = "sha256")
if (!identical(hash, raw_sha256)) stop("Raw data checksum changed. Review the source before rebuilding.")
raw <- read.csv(raw_file, check.names = FALSE, na.strings = c("", "NA"), fileEncoding = "UTF-8")
# The CSV's first header is blank; pandas displays it as "Unnamed: 0".
if (identical(names(raw)[1], "")) names(raw)[1] <- "Unnamed: 0"
stopifnot(nrow(raw) == 207L, ncol(raw) == 41L,
          identical(raw$ID, raw[["Unnamed: 0"]]), !anyDuplicated(raw$ID))

# Preserve raw strings and record every exclusion; never edit the supplied CSV.
txt <- function(x) { x <- trimws(as.character(x)); x[is.na(x) | x == ""] <- NA_character_; x }
alt_raw <- txt(raw$Altitude)
parse_altitude <- function(x) {
  if (is.na(x)) return(c(low = NA, high = NA, midpoint = NA))
  x <- gsub("\\s+", "", toupper(x))
  if (!grepl("^[0-9]+(\\.[0-9]+)?([-~A][0-9]+(\\.[0-9]+)?)?$", x))
    return(c(low = NA, high = NA, midpoint = NA))
  bounds <- as.numeric(strsplit(x, "[-~A]")[[1]])
  if (length(bounds) == 2L && bounds[1] > bounds[2])
    return(c(low = NA, high = NA, midpoint = NA))
  c(low = min(bounds), high = max(bounds), midpoint = mean(bounds))
}
alt <- t(vapply(alt_raw, parse_altitude, numeric(3)))
alt_flag <- ifelse(is.na(alt_raw), "missing",
                   ifelse(is.na(alt[, "midpoint"]), "unparsed",
                          ifelse(alt[, "high"] > 3000, "unit_unverified", "usable")))
# The source has no unit column. Do not silently convert high values from feet.
altitude <- ifelse(alt_flag == "usable", alt[, "midpoint"], NA_real_)
variety_raw <- txt(raw$Variety)
variety <- variety_raw
variety[tolower(variety) %in% c("unknown", "unknow")] <- NA_character_
process_raw <- txt(raw[["Processing Method"]])
process_map <- c("Washed / Wet" = "Washed", "Natural / Dry" = "Natural",
                 "Pulped natural / honey" = "Honey")
process <- unname(process_map[process_raw])
moisture <- raw[["Moisture Percentage"]]
moisture_flag <- ifelse(is.na(moisture), "missing",
                        ifelse(moisture <= 0 | moisture > 100, "invalid_or_placeholder", "usable"))
moisture[moisture_flag != "usable"] <- NA_real_
bag_weight <- suppressWarnings(as.numeric(sub("\\s*kg$", "", txt(raw[["Bag Weight"]]))))

d <- data.frame(
  sample_id = raw$ID, country = txt(raw[["Country of Origin"]]),
  variety_raw = variety_raw, variety = variety,
  processing_raw = process_raw, processing = process,
  altitude_raw = alt_raw, altitude_low = alt[, "low"], altitude_high = alt[, "high"],
  altitude = altitude, altitude_flag = alt_flag,
  moisture_raw = raw[["Moisture Percentage"]], moisture = moisture, moisture_flag = moisture_flag,
  category_one_defects = raw[["Category One Defects"]],
  category_two_defects = raw[["Category Two Defects"]], quakers = raw$Quakers,
  bag_weight_raw = raw[["Bag Weight"]], bag_weight_kg = bag_weight,
  bag_weight_flag = ifelse(bag_weight > 1000, "possible_lot_weight", "not_flagged"),
  total_points = raw[["Total Cup Points"]], raw[, sensory_names, drop = FALSE],
  check.names = FALSE
)
d$altitude_500 <- d$altitude / 500
d$log_defects <- log1p(d$category_two_defects)
# Thresholds depend on predictor frequencies, never on the quality outcome.
country_counts <- sort(table(d$country), decreasing = TRUE)
variety_counts <- sort(table(d$variety), decreasing = TRUE)
common_countries <- names(country_counts[country_counts >= 10])
common_varieties <- names(variety_counts[variety_counts >= 10])
d$country_group <- ifelse(d$country %in% common_countries, d$country, "Other origins")
d$variety_group <- ifelse(is.na(d$variety), NA_character_,
                          ifelse(d$variety %in% common_varieties, d$variety, "Other known varieties"))
model_fields <- c("total_points", "altitude_500", "moisture", "log_defects",
                  "processing", "country_group", "variety_group")
d$model_eligible <- complete.cases(d[, model_fields])
reasons <- vapply(seq_len(nrow(d)), function(i) {
  r <- c(if (is.na(d$altitude[i])) paste0("altitude_", d$altitude_flag[i]),
         if (is.na(d$moisture[i])) paste0("moisture_", d$moisture_flag[i]),
         if (is.na(d$variety[i])) "variety_missing_or_unknown",
         if (is.na(d$processing[i])) ifelse(is.na(d$processing_raw[i]),
                                           "processing_missing", "processing_rare"))
  paste(r, collapse = "; ")
}, character(1))
d$model_exclusion_reason <- reasons

column_audit <- data.frame(
  variable = names(raw), missing = vapply(raw, function(x) sum(is.na(x)), integer(1)),
  distinct_nonmissing = vapply(raw, function(x) length(unique(x[!is.na(x)])), integer(1)),
  row.names = NULL
)
audit <- data.frame(
  check = c("Raw samples", "Raw columns", "Duplicated records excluding index columns",
            "Origins", "Altitude missing", "Altitude unit unverified", "Altitude unparsed",
            "Variety blank", "Variety unknown or misspelled unknown", "Processing blank",
            "Processing outside three common methods", "Moisture unusable", "Suspicious bag weights",
            "Main model complete cases"),
  value = c(nrow(raw), ncol(raw), sum(duplicated(raw[, !names(raw) %in% c("ID", "Unnamed: 0")])),
            length(country_counts), sum(alt_flag == "missing"), sum(alt_flag == "unit_unverified"),
            sum(alt_flag == "unparsed"), sum(is.na(variety_raw)),
            sum(tolower(variety_raw) %in% c("unknown", "unknow")), sum(is.na(process_raw)),
            sum(!is.na(process_raw) & is.na(process)), sum(moisture_flag != "usable"),
            sum(bag_weight > 1000, na.rm = TRUE), sum(d$model_eligible))
)
save_result(list(data = d, audit = audit, column_audit = column_audit, raw_sha256 = hash,
                 common_countries = common_countries, common_varieties = common_varieties,
                 constant_columns = names(raw)[vapply(raw, function(x) length(unique(x)) == 1L, logical(1))]), out)
