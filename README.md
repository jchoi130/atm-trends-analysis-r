# ATM Trends Analysis in Australia

This project analyses long-term trends in ATM withdrawals and cash usage in Australia using R.

The analysis examines changes in withdrawal behaviour, ATM availability, and seasonal cash withdrawal patterns over multiple decades.

It was completed for an **R for Data Analytics** assignment and achieved a **Distinction grade**, demonstrating strong data analysis and programming skills using R. The project is now presented as a beginner-friendly learning example for university students.

## Learning Goals

By reading and running this project, students can practise:

- importing Excel files into R
- cleaning column names with `janitor`
- reshaping data from wide format to long format with `pivot_longer`
- joining related datasets with `left_join`
- creating calculated variables with `mutate`
- making basic visualisations with `ggplot2`
- running simple correlation, regression, and ANOVA analyses

## Project Structure

```text
.
|-- analysis.R
|-- README.md
|-- atm-trends-analysis-r.Rproj
|-- c04-1-hist.xlsx
`-- Device_Statistics.xlsx
```

The Excel files are kept in the project root so that the script stays close to the original submitted assignment.

## How to Run the Analysis

1. Install R and RStudio.
2. Open `atm-trends-analysis-r.Rproj` in RStudio.
3. Open `analysis.R`.
4. Run the script from top to bottom.

If R says that a package is missing, install it once in the Console. For example:

```r
install.packages("readxl")
```

The script uses these packages:

```r
install.packages(c(
  "readxl",
  "dplyr",
  "ggplot2",
  "lubridate",
  "janitor",
  "zoo",
  "scales",
  "tidyr"
))
```

## Data

The project uses two Excel workbooks:

- `c04-1-hist.xlsx`: monthly ATM cash withdrawal data
- `Device_Statistics.xlsx`: quarterly ATM and EFTPOS terminal counts

Together, these datasets cover:

- monthly ATM withdrawal data
- ATM terminal counts
- EFTPOS terminal counts

The ATM withdrawal workbook includes descriptive metadata above the data. The script uses `skip = 10` so R starts reading from the row containing the series IDs.

## Key Variables

| Variable | Meaning | Unit |
| --- | --- | --- |
| `Date` | Month of observation | First day of month |
| `withdrawals` | Number of ATM withdrawals | Thousands |
| `total_value` | Total ATM withdrawal value | AUD millions |
| `atm_terminals` | Number of ATM terminals | Count |
| `eftpos_terminals` | Number of EFTPOS terminals | Count |
| `avg_withdrawal_size` | Average value of one ATM withdrawal | AUD |
| `avg_value_per_atm` | Monthly withdrawal value per ATM terminal | AUD |
| `decade` | Decade used for grouped summaries | Year group |
| `month_num` | Month name used for seasonal analysis | Month |

## Analysis Questions

The script explores:

1. The distribution of average withdrawal value per ATM.
2. The relationship between ATM terminal numbers and withdrawals before and after 2010.
3. The historical trend in ATM terminal numbers.
4. Monthly patterns in average ATM withdrawal size.

These questions align with the original analysis focus:

- distribution of withdrawal value per ATM
- relationship between ATM numbers and withdrawals before and after 2010
- time-series trends in the ATM network
- seasonal cash withdrawal patterns

## Key Insights

The analysis highlights several long-term changes in Australian cash usage:

- ATM usage has declined significantly as digital payments have become more common.
- Remaining ATMs handle a higher average withdrawal value.
- Before 2010, ATM availability had a stronger relationship with withdrawal activity.
- After 2010, the data show a shift toward cashless behaviour.
- December shows peak withdrawal activity, reflecting seasonal cash usage patterns.

## Method Notes

The withdrawal data are monthly, while the terminal data are quarterly. The script uses `na.locf()` to carry each quarterly terminal count forward until the next quarterly value appears.

This is a practical assignment-level approach, but students should understand the assumption: monthly withdrawal values are being compared with the most recent available quarterly terminal count.

The correlation and regression results are descriptive. They show relationships in the historical data, but they do not prove that ATM terminal numbers caused withdrawal behaviour to change.

## Suggested Improvements

To extend the project without changing the original assignment too much, students could:

- add short comments explaining each plot
- write one paragraph interpreting each statistical result
- save selected plots manually from RStudio
- add source links for the original datasets
- create an optional R Markdown or Quarto report after understanding the script

## Tools and Skills

Tools used in the project include:

- R programming
- `dplyr`, `ggplot2`, `tidyr`, and `lubridate`
- time-series analysis
- statistical modelling

Skills demonstrated include:

- data cleaning and transformation
- time-series analysis
- statistical analysis using regression and ANOVA
- data visualisation
- business insight generation
