library(tidyverse)

data_dir   <- "C:/Users/User/Downloads/dataverse_files"
ghana_dir  <- file.path(data_dir, "Ghana/Thin_Images_Ghana/Thin Images Ghana/Thin Images With Annotations")
uganda_dir <- file.path(data_dir, "Uganda/Thin_Uganda")

# read every label file in a folder into one table: one row per box
read_labels <- function(folder, site) {
  tibble(file = list.files(folder, full.names = TRUE)) |>
    mutate(image = tools::file_path_sans_ext(basename(file)),
           line  = map(file, \(f) readLines(f, warn = FALSE))) |>
    unnest(line) |>
    mutate(line = str_squish(line)) |>
    filter(line != "") |>
    separate_wider_delim(line, delim = " ",
                         names = c("class_id", "xc", "yc", "w", "h")) |>   # stops with an error if a line is not 5 numbers
    mutate(site = site,
           class_id = as.integer(class_id),
           across(c(xc, yc, w, h), as.numeric)) |>
    select(site, image, class_id, xc, yc, w, h)
}

boxes <- bind_rows(
  read_labels(file.path(ghana_dir, "labels_yolo"), "Ghana"),
  read_labels(file.path(uganda_dir, "Labels-YOLO"), "Uganda")
)

# Ghana class names come from label.txt (line 1 = class 0, line 2 = class 1, ...)
ghana_names <- readLines(file.path(ghana_dir, "label.txt"), warn = FALSE)
ghana_names <- ghana_names[str_trim(ghana_names) != ""]
ghana_names <- tibble(class_id = seq_along(ghana_names) - 1L, class_name = ghana_names)

# Uganda has no label.txt, but its CSV copy of the boxes has the class names
uganda_csv <- read_csv(file.path(uganda_dir, "Labels-CSV.csv"), show_col_types = FALSE)

# A. total boxes per site
boxes |> count(site, name = "total_boxes")

# B. Ghana: boxes per class number, with the name from label.txt
boxes |> filter(site == "Ghana") |> count(class_id, name = "boxes") |> left_join(ghana_names, by = "class_id")

# C. Uganda: boxes per class number (YOLO files)
boxes |> filter(site == "Uganda") |> count(class_id, name = "boxes")

# D. Uganda: boxes per class name (CSV file)
uganda_csv |> count(Class, name = "boxes")
