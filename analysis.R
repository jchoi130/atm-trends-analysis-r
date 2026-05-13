# ================================================================
# MATH 2032 - R for Data Analytics
# Assessment 2 - Project Part 2
# ATM Trends Analysis in Australia
# ================================================================
#
# Assignment workflow:
# 1. Load ATM withdrawal data
# 2. Load ATM and EFTPOS terminal data
# 3. Join the datasets
# 4. Create derived variables
# 5. Produce plots and statistical summaries
#
# Beginner note:
# If a package is missing, install it once in the Console, for example:
# install.packages("readxl")

# ---- Libraries ----
library(readxl)
library(dplyr)
library(ggplot2)
library(lubridate)
library(janitor)
library(zoo)
library(scales)
library(tidyr)

# ================================================================
# 1. ATM WITHDRAWAL DATA  (c04-1-hist.xlsx)
# ================================================================

# The first 10 rows of the Excel file contain metadata, not monthly data.
# skip = 10 starts reading from the row where the data series begin.
atm <- read_excel("c04-1-hist.xlsx", skip = 10) %>%
  # Keep only the first 3 columns:
  # date, number of withdrawals, and total withdrawal value.
  select(1:3) %>%
  # Give the columns simpler temporary names.
  rename(
    Date_raw = 1,
    withdrawals = 2,
    total_value = 3
  ) %>%
  # Convert the Excel date to a normal R Date and standardise it to
  # the first day of each month.
  mutate(
    Date_raw = as.Date(Date_raw),
    Date = make_date(year(Date_raw), month(Date_raw), 1)
  ) %>%
  select(Date, withdrawals, total_value) %>%
  clean_names()

# atm now has:
# date        = month
# withdrawals = number of withdrawals, in thousands
# total_value = total withdrawal value, in $ millions

# ================================================================
# 2. TERMINAL DATA  (Device_Statistics.xlsx)
#    Quarterly data: March, June, September, December
# ================================================================

# ATM terminals sheet
terminals_atm <- read_excel("Device_Statistics.xlsx", sheet = 1) %>%
  clean_names()

# EFTPOS terminals sheet
terminals_eft <- read_excel("Device_Statistics.xlsx", sheet = 2) %>%
  clean_names()

# ---- Pivot ATM terminals from wide format to long format ----
# The Excel file has one row per year and one column per quarter.
# pivot_longer() changes this into one row per quarter.
terminals_atm_long <- terminals_atm %>%
  pivot_longer(
    cols = c("march", "june", "september", "december"),
    names_to = "quarter",
    values_to = "atm_terminals"
  ) %>%
  mutate(
    month = case_when(
      quarter == "march" ~ 3,
      quarter == "june" ~ 6,
      quarter == "september" ~ 9,
      quarter == "december" ~ 12
    ),
    Date = make_date(year, month, 1)
  ) %>%
  select(Date, atm_terminals)

# ---- Pivot EFTPOS terminals ----
terminals_eft_long <- terminals_eft %>%
  pivot_longer(
    cols = c("march", "june", "september", "december"),
    names_to = "quarter",
    values_to = "eftpos_terminals"
  ) %>%
  mutate(
    month = case_when(
      quarter == "march" ~ 3,
      quarter == "june" ~ 6,
      quarter == "september" ~ 9,
      quarter == "december" ~ 12
    ),
    Date = make_date(year, month, 1)
  ) %>%
  select(Date, eftpos_terminals)

# ================================================================
# 3. COMBINE DATASETS
# ================================================================

# clean_names() changed "Date" to "date", so rename it back for joining.
atm <- atm %>%
  rename(Date = date)

# Combine ATM withdrawal data with ATM and EFTPOS terminal data.
combined <- atm %>%
  left_join(terminals_atm_long, by = "Date") %>%
  left_join(terminals_eft_long, by = "Date") %>%
  arrange(Date)

# Terminal counts are quarterly, but withdrawals are monthly.
# na.locf() carries the most recent quarterly terminal count forward
# until the next quarterly value appears.
combined <- combined %>%
  mutate(
    atm_terminals = na.locf(atm_terminals, na.rm = FALSE),
    eftpos_terminals = na.locf(eftpos_terminals, na.rm = FALSE)
  )

# ================================================================
# 4. CREATE DERIVED VARIABLES
# ================================================================

combined <- combined %>%
  mutate(
    # withdrawals is in thousands and total_value is in $ millions.
    # This converts both into normal units before calculating averages.
    avg_withdrawal_size = (total_value * 1e6) / (withdrawals * 1e3),
    avg_value_per_atm = (total_value * 1e6) / atm_terminals,
    decade = floor(year(Date) / 10) * 10,
    year_num = year(Date),
    month_num = month(Date, label = TRUE, abbr = TRUE)
  )

# ================================================================
# 5. ANALYSIS
# ================================================================

# ----------------------------------------------------
# A1. Distribution of Average Value per ATM Terminal
# ----------------------------------------------------

ggplot(combined, aes(avg_value_per_atm)) +
  geom_histogram(bins = 30) +
  labs(
    title = "Distribution of Average Value per ATM Terminal",
    x = "Average value per ATM ($)",
    y = "Number of months"
  )

ggplot(combined, aes(avg_value_per_atm, fill = factor(decade))) +
  geom_histogram(bins = 30, alpha = 0.6, position = "identity") +
  labs(
    title = "Average Value per ATM Terminal by Decade",
    x = "Average value per ATM ($)",
    fill = "Decade"
  )

combined %>%
  group_by(decade) %>%
  summarise(
    mean = mean(avg_value_per_atm, na.rm = TRUE),
    median = median(avg_value_per_atm, na.rm = TRUE),
    sd = sd(avg_value_per_atm, na.rm = TRUE),
    min = min(avg_value_per_atm, na.rm = TRUE),
    max = max(avg_value_per_atm, na.rm = TRUE)
  )

# ----------------------------------------------------
# A2. ATM Terminals vs Withdrawals (before/after 2010)
# ----------------------------------------------------

before_2010 <- combined %>%
  filter(year(Date) < 2010)

after_2010 <- combined %>%
  filter(year(Date) >= 2010)

ggplot(before_2010, aes(atm_terminals, withdrawals)) +
  geom_point() +
  geom_smooth(method = "lm") +
  labs(
    title = "ATM Terminals vs Withdrawals (Before 2010)",
    x = "ATM terminals",
    y = "Withdrawals (000s)"
  )

ggplot(after_2010, aes(atm_terminals, withdrawals)) +
  geom_point() +
  geom_smooth(method = "lm") +
  labs(
    title = "ATM Terminals vs Withdrawals (After 2010)",
    x = "ATM terminals",
    y = "Withdrawals (000s)"
  )

cor(before_2010$atm_terminals, before_2010$withdrawals, use = "complete.obs")
cor(after_2010$atm_terminals, after_2010$withdrawals, use = "complete.obs")

summary(lm(withdrawals ~ atm_terminals, data = before_2010))
summary(lm(withdrawals ~ atm_terminals, data = after_2010))

# ----------------------------------------------------
# A3. Historical Trend in ATM Terminals
# ----------------------------------------------------

ggplot(combined, aes(Date, atm_terminals)) +
  geom_line() +
  labs(
    title = "Number of ATM Terminals Over Time",
    x = "Year",
    y = "ATM terminals"
  )

summary(lm(atm_terminals ~ year_num, data = combined))

# ----------------------------------------------------
# A4. Monthly Pattern in Average Withdrawal Size
# ----------------------------------------------------

monthly_avg <- combined %>%
  group_by(month_num) %>%
  summarise(mean_avg_withdrawal = mean(avg_withdrawal_size, na.rm = TRUE))

ggplot(monthly_avg, aes(month_num, mean_avg_withdrawal)) +
  geom_col() +
  labs(
    title = "Average Withdrawal Size by Month",
    x = "Month",
    y = "Average withdrawal ($)"
  ) +
  scale_y_continuous(labels = dollar_format())

anova(lm(avg_withdrawal_size ~ month_num, data = combined))

# ================================================================
# END OF SCRIPT
# ================================================================
