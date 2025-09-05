# Load packages
if (!require(pacman)) install.packages("pacman")
pacman::p_load(tidyverse, pdftools, officer, stringr, fs)

# Define your folder and keywords
folder_path <- "//wright-pierce.com/wpmfs/vol4/ENG/FL/Lakeland/22214-SouthwestLakelandSewerUpgrades/Technical/0-Data/From City SW WW Expansion"
#folder_path <- choose.dir()
keywords <- c("future flow", "peak flow", "inflow", "wet well", "design flow", "gpm", "gpd", "head", "discharge", "demand", "english oaks", "airside center", "lift station", "L3710", "L3730")
keywords <- c("geotech", "masterplan", "master plan")


# Helper to extract text from files
extract_text <- function(file) {
  ext <- tolower(path_ext(file))
  tryCatch({
    if (ext == "pdf") {
      paste(pdf_text(file), collapse = " ")
    } else if (ext %in% c("docx", "doc")) {
      doc <- read_docx(file)
      paste(docx_summary(doc)$text, collapse = " ")
    } else if (ext == "txt") {
      read_file(file)
    } else {
      NA
    }
  }, error = function(e) NA)
}

# Process all files
files <- dir_ls(folder_path, recurse = TRUE, regexp = "\\.(pdf|docx|doc|txt)$")

results <- tibble(file = files) %>%
  mutate(
    text = map_chr(file, extract_text),
    found = map(text, ~ keywords[str_detect(tolower(.x), keywords)]),
    has_keyword = map_lgl(found, ~ length(.x) > 0)
  ) %>%
  filter(has_keyword)

# Show matching files
print(results %>% select(file, found))

#write_csv(results %>% select(file, found), "keyword_hits.csv")

