# 00_get_data.R
# Downloads the 2024 Federal AI Use Case Inventory and its data dictionary
# into data/raw/. Run once before rendering the notebooks.
#
# The repository contains two 2024 files. I use 2024_consolidated_ai_inventory_raw_v2.csv 
# (2,133 use cases, 41 agencies), which matches the README totals; the original 
# file (1,757 use cases) predates OMB’s addition of 376 use cases.
# Archived copy: DataLumos/ICPSR, DOI 10.3886/E220361V2

library(here)

base <- "https://raw.githubusercontent.com/ombegov/2024-Federal-AI-Use-Case-Inventory/main/"

files <- c(
  "data/2024_consolidated_ai_inventory_raw_v2.csv",
  "validation/data_dictionary.yaml"
)

dir.create(here("data", "raw"), recursive = TRUE, showWarnings = FALSE)

for (f in files) {
  dest <- here("data", "raw", basename(f))
  if (!file.exists(dest)) download.file(paste0(base, f), dest, mode = "wb")
}

