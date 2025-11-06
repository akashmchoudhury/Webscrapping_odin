# Install & load libraries
packages <- c("chromote", "rvest", "dplyr", "writexl", "stringr")
new_packages <- packages[!(packages %in% installed.packages()[,"Package"])]
if(length(new_packages)) install.packages(new_packages)

library(chromote)
library(rvest)
library(dplyr)
library(writexl)
library(stringr)

# Define file path and URL
save_dir <- "D:/work/Thor"
if(!dir.exists(save_dir)) dir.create(save_dir, recursive = TRUE)
company_url <- "https://builtin.com/company/foxglove"

# Start Chromote session
b <- ChromoteSession$new()
b$Page$navigate(company_url)

# Wait for page to load fully
Sys.sleep(5)

# Get the rendered HTML
html_content <- b$DOM$getDocument()
page_source <- b$DOM$getOuterHTML(html_content$root$nodeId)$outerHTML
page <- read_html(page_source)

# Extract Company Name
company_name <- page %>% html_node("h1") %>% html_text(trim = TRUE)

# Extract HQ Location
hq_location <- page %>% html_node(".font-barlow.fw-medium.fs-md.text-gray-04") %>% html_text(trim = TRUE)

# Extract Website
website <- page %>% html_nodes("a.font-barlow.ms-sm.hover-underline") %>% html_attr("href") %>% str_subset("^http") %>% .[1]

# Create DataFrame
company_data <- tibble(
  Company_Name = company_name,
  HQ_Location = hq_location,
  Website = website,
  Profile_URL = company_url
)

# Save to Excel
file_path <- file.path(save_dir, "builtin_company_detailed.xlsx")
write_xlsx(company_data, file_path)

cat("✅ Extraction complete!\n")
cat("📂 Excel file saved at:", normalizePath(file_path), "\n")

print(company_data)

# Close Chromote
b$close()
