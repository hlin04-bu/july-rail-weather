# Weather and Train Arrival Delays in Great Britain

This MA 678 final project examines how temperature, precipitation, and wind speed were associated with hourly mean recorded train arrival delays across Great Britain in July 2026.

## Report and presentation

- [LaTeX Final.pdf](LaTeX%20Final.pdf) — final report
- [Slides Final.pdf](Slides%20Final.pdf) — final presentation

## Run the analysis

Open [July-GB-Weather.Rmd](July-GB-Weather.Rmd) in RStudio. Keep the four CSVs in the same folder, install `rmarkdown` and `sandwich` if needed, and select **Knit** to generate the HTML analysis.

| File | Contents |
| --- | --- |
| [july-gb-arrivals.csv](july-gb-arrivals.csv) | Hourly mean recorded delay and counts of scheduled arrivals, recorded arrivals, and missing delays. |
| [july-gb-weather.csv](july-gb-weather.csv) | Hourly temperature, precipitation, and wind speed. |
| [station-coverage.csv](station-coverage.csv) | Station coverage and coordinates. |
| [weather-grid-weights.csv](weather-grid-weights.csv) | Coordinates and station weights for the 48 weather grid points. |
