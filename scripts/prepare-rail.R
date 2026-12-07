library(data.table)

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
rail <- fread(args[1], select = c("station_code", "station_name", "date", "scheduled_arrival", "delay_seconds"))
stations <- fread(args[2], select = c("crsCode", "lat", "long", "constituentCountry"))
setnames(stations, "crsCode", "station_code")
stopifnot(!anyDuplicated(stations$station_code))

dates <- seq(as.IDate("2026-07-06"), as.IDate("2026-07-31"), by = "day")
dates <- dates[as.integer(format(dates, "%u")) <= 5L]
rail[, date := as.IDate(date)]
rail <- rail[date %in% dates & grepl("^([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$", scheduled_arrival)]
rail[, hour := as.integer(substr(scheduled_arrival, 1L, 2L))]
rail <- rail[hour %between% c(5L, 23L)]

coverage <- merge(rail[, .(scheduled_rows = .N, recorded_arrivals = sum(is.finite(delay_seconds))),
                        by = .(station_code, station_name)], stations, by = "station_code", all.x = TRUE)
stopifnot(!anyDuplicated(coverage$station_code))
fwrite(coverage, file.path(args[3], "station-coverage.csv"))
print(coverage[, .(stations = .N, rows = sum(scheduled_rows), recorded = sum(recorded_arrivals)),
               by = constituentCountry])
print(coverage[is.na(lat), .(station_code, station_name)])

grid <- coverage[is.finite(lat) & is.finite(long),
                 .(station_count = .N), by = .(latitude = round(lat), longitude = round(long))]
setorder(grid, latitude, longitude)
grid[, weight := station_count / sum(station_count)]
fwrite(grid, file.path(args[3], "weather-grid-weights.csv"))

located <- coverage[is.finite(lat) & is.finite(long), station_code]
stopifnot(all(coverage[station_code %in% located, constituentCountry] %in% c("england", "scotland", "wales")))

hourly <- rail[station_code %in% located, .(
  scheduled_rows = .N, recorded_arrivals = sum(is.finite(delay_seconds)),
  mean_delay_sec = mean(delay_seconds[is.finite(delay_seconds)])
), by = .(date, hour)]
hourly[, missing_delays := scheduled_rows - recorded_arrivals]
hourly[, local_hour := paste(date, sprintf("%02d:00", hour))]
setorder(hourly, date, hour)
stopifnot(nrow(hourly) == 380L, all(hourly$recorded_arrivals > 0L))
fwrite(hourly[, .(local_hour, scheduled_rows, recorded_arrivals, missing_delays, mean_delay_sec)],
       file.path(args[3], "july-gb-arrivals.csv"))
