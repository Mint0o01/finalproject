library(finalproject)
library(ggplot2)
data(gunleg)
data(cdcfiremort)
panel <- link_mortality(policy_counts(gunleg), cdcfiremort)
annual <- do.call(rbind, lapply(split(panel, panel$year), function(z) {
  data.frame(year = z$year[1], deaths = sum(z$deaths),
             mean_rate = mean(z$death_rate),
             lower = unname(quantile(z$death_rate, 0.25)),
             upper = unname(quantile(z$death_rate, 0.75)))
}))
overview <- ggplot(annual, aes(year, mean_rate)) +
  geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#CDE5EB") +
  geom_line(colour = "#155875", linewidth = 1) +
  geom_point(colour = "#155875", size = 2) +
  scale_x_continuous(breaks = seq(2014, 2024, 2)) +
  labs(x = NULL, y = "Age-adjusted deaths per 100,000",
       title = "Firearm mortality across 51 jurisdictions",
       subtitle = "The line shows the mean. Shading covers the middle 50% of rates.") +
  theme_minimal(base_size = 11)
dir.create("man/figures", showWarnings = FALSE, recursive = TRUE)
ggsave("man/figures/mortality.png", plot = overview, width = 7.4,
       height = 4, dpi = 180, bg = "white")
