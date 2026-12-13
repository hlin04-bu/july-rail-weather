# Weather and Train Arrival Delays in Great Britain

This project examines how hourly temperature, precipitation, and wind speed relate to recorded train delays in July 2026.

## Run the analysis

Open July-GB-Weather.Rmd in RStudio. Install rmarkdown and sandwich if needed, then select Knit. The four CSV files are plain data with column headers.

| File | Contents |
| --- | --- |
| july-gb-arrivals.csv | Hourly recorded delay and arrival counts from the Geminos collection of National Rail Historical Service Performance records. |
| july-gb-weather.csv | Hourly averages of ERA5 temperature, precipitation, and wind speed from Open-Meteo. |
| station-coverage.csv | Station counts and coordinate matches used in the notebook's coverage summary. |
| weather-grid-weights.csv | Coordinates and station weights for the 48 weather grid points. |

## Rebuild the inputs

The included hourly CSVs are sufficient for the model. Rebuilding the rail inputs requires the original Geminos dataset.csv and station_reference.csv, plus the data.table package. The weather download requires jsonlite and internet access.

    Rscript scripts/prepare-rail.R /path/to/dataset.csv /path/to/station_reference.csv .
    Rscript scripts/download-weather.R weather-grid-weights.csv july-gb-weather.csv

## Report

The report folder contains the final LaTeX file and its figures. Compile main.tex with XeLaTeX from that folder.

The exact final Overleaf ZIP is [Final-Overleaf-Project.zip](Final-Overleaf-Project.zip).

The latest PDFs are [LaTeX Final.pdf](LaTeX%20Final.pdf) and [Slides Final.pdf](Slides%20Final.pdf).
