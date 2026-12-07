args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
grid <- read.csv(args[1])
stopifnot(nrow(grid) > 1L, all(grid$station_count > 0L))
variables <- c("temperature_2m", "precipitation", "wind_speed_10m")

url <- paste0(
  "https://archive-api.open-meteo.com/v1/archive?",
  "latitude=", paste(grid$latitude, collapse = ","),
  "&longitude=", paste(grid$longitude, collapse = ","),
  "&start_date=2026-07-06&end_date=2026-07-31",
  "&hourly=", paste(variables, collapse = ","),
  "&models=era5&timezone=GMT&cell_selection=nearest",
  "&elevation=", paste(rep("nan", nrow(grid)), collapse = ",")
)
weather <- jsonlite::fromJSON(url, simplifyVector = FALSE)
stopifnot(length(weather) == nrow(grid))
timestamp <- weather[[1L]]$hourly$time
stopifnot(length(timestamp) == 624L)

for (i in seq_len(nrow(grid))) {
  series <- weather[[i]]
  stopifnot(
    series$latitude == grid$latitude[i], series$longitude == grid$longitude[i],
    series$utc_offset_seconds == 0, identical(series$hourly$time, timestamp)
  )
}
weights <- grid$station_count / sum(grid$station_count)
weighted_weather <- vapply(variables, function(variable) {
  values <- vapply(weather, function(series) {
    as.numeric(unlist(series$hourly[[variable]]))
  }, numeric(length(timestamp)))
  stopifnot(all(is.finite(values)))
  round(drop(values %*% weights), 3)
}, numeric(length(timestamp)))

hour <- substr(timestamp, 12L, 16L)
weekday <- as.integer(format(as.Date(substr(timestamp, 1L, 10L)), "%u"))
keep <- weekday <= 5L & hour >= "04:00" & hour <= "22:00"
stopifnot(sum(keep) == 380L)
output <- data.frame(
  utc_hour = sub("T", " ", timestamp[keep], fixed = TRUE),
  temp_c = weighted_weather[keep, "temperature_2m"],
  rain_mm = weighted_weather[keep, "precipitation"],
  wind_kmh = weighted_weather[keep, "wind_speed_10m"]
)
write.csv(output, args[2], row.names = FALSE)
