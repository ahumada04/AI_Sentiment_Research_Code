# install.packages("ggplot2")
# install.packages("dplyr")
# install.packages("tidyr")
# install.packages("jsonlite") 

library(ggplot2)
library(dplyr)
library(tidyr)
library(jsonlite) 

plot_cassp <- function(df, sch_code, 
                       test_id, target_sch, 
                       category, subcategory = NULL, 
                       y_var, alpha = 0.05) {
  json_path="data/group_ids.json"
  if (!file.exists(json_path)) {
    stop(paste("JSON file not found at:", json_path))
  }
  
  group_map <- jsonlite::fromJSON(json_path)
  
  # Fetch the appropriate ID based on whether it's nested or flat
  if (is.null(subcategory)) {
    group_id <- group_map[[category]]
  } else {
    group_id <- group_map[[category]][[subcategory]]
  }
  
  # Validate that a matching group_id was found
  if (is.null(group_id)) {
    stop("Invalid category/subcategory combination. Please check your JSON mapping.")
  }
  
  # Create a human-readable name for the plot title
  subgroup_name <- if (is.null(subcategory)) category else paste(category, subcategory, sep = " : ")
  
  test_label <- if (test_id == 1) "ELA" else "Math"
  ci_level   <- paste0(round((1 - alpha) * 100), "% CI")          
  
  df_test <- df %>% filter(test_id == !!test_id)
  df_targ <- df_test %>% filter(school_code == sch_code)
  
  charter_avg <- df_test %>%
    filter(subgroup_id == group_id, !is.na(charter), !is.na(.data[[y_var]])) %>%
    group_by(test_year, charter) %>%
    summarise(
      avg  = mean(.data[[y_var]], na.rm = TRUE),
      se   = sd(.data[[y_var]], na.rm = TRUE) / sqrt(n()),
      ymin = avg - qt(1 - alpha / 2, df = n() - 1) * se,          
      ymax = avg + qt(1 - alpha / 2, df = n() - 1) * se,          
      .groups = "drop"
    ) %>%
    select(-se)
  
  ggplot(
    data = df_test %>% filter(subgroup_id == group_id),
    aes(x = test_year, y = .data[[y_var]], group = factor(school_code))
  ) +
    
    geom_ribbon(
      data = charter_avg %>% filter(charter == "Y"),
      aes(x = test_year, ymin = ymin, ymax = ymax, group = 1),
      fill = "#2196F3", alpha = 0.15, inherit.aes = FALSE
    ) +
    geom_ribbon(
      data = charter_avg %>% filter(charter == "N"),
      aes(x = test_year, ymin = ymin, ymax = ymax, group = 1),
      fill = "#4CAF50", alpha = 0.15, inherit.aes = FALSE
    ) +
    
    geom_line(
      data = charter_avg %>% filter(charter == "Y"),
      aes(x = test_year, y = avg, group = 1, color = "Charter (Y)"),
      linewidth = 1.2, inherit.aes = FALSE
    ) +
    geom_line(
      data = charter_avg %>% filter(charter == "N"),
      aes(x = test_year, y = avg, group = 1, color = "Non-Charter (N)"),
      linewidth = 1.2, inherit.aes = FALSE
    ) +
    
    geom_line(
      data = df_targ %>% filter(subgroup_id == group_id),
      aes(color = "Target School"),
      linewidth = 1.5
    ) +
    
    scale_color_manual(
      name   = "Legend",
      values = c(
        "Charter (Y)"     = "#2196F3",
        "Non-Charter (N)" = "#4CAF50",
        "Target School"   = "red"
      )
    ) +
    scale_x_continuous(breaks = sort(unique(df_test$test_year))) +
    
    labs(
      title    = paste(target_sch, "CASSP", test_label),
      subtitle = paste0(y_var, " | Subgroup: ", subgroup_name, "\n",
                        "Shaded bands show ", ci_level, " around group mean"),
      x        = "Year",
      y        = y_var
    ) +
    theme_minimal()
}


plot_frpm <- function(df, sch_code, target_sch, alpha = 0.05) {
  ci_level <- paste0(round((1 - alpha) * 100), "% CI")
  y_var <- "percent_eligible_frpm_k_12"
  
  df_targ <- df %>% filter(school_code == sch_code)
  
  charter_avg <- df %>%
    filter(!is.na(charter), !is.na(.data[[y_var]])) %>%
    group_by(year, charter) %>%
    summarise(
      avg  = mean(.data[[y_var]], na.rm = TRUE),
      se   = sd(.data[[y_var]], na.rm = TRUE) / sqrt(n()),
      ymin = avg - qt(1 - alpha / 2, df = n() - 1) * se,
      ymax = avg + qt(1 - alpha / 2, df = n() - 1) * se,
      .groups = "drop"
    ) %>%
    select(-se)
  ## Summary table
  charter_tbl <- df %>%
    filter(charter == "Y", !is.na(.data[[y_var]])) %>%
    group_by(year) %>%
    summarise(
      Charter = mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  public_tbl <- df %>%
    filter(charter == "N", !is.na(.data[[y_var]])) %>%
    group_by(year) %>%
    summarise(
      Public = mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  school_tbl <- df_targ %>%
    group_by(year) %>%
    summarise(
      !!target_sch := mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  result_table <- charter_tbl %>%
    full_join(public_tbl, by = "year") %>%
    full_join(school_tbl, by = "year") %>%
    arrange(year)
  
  print(
    knitr::kable(
      result_table,
      caption = paste(target_sch, "FRPM Eligibility"),
      digits = 3,
      align = "c"
    )
  )
  
  ggplot(
    data = df,
    aes(x = year, y = .data[[y_var]], group = factor(school_code))
  ) +
    
    geom_ribbon(
      data = charter_avg %>% filter(charter == "Y"),
      aes(x = year, ymin = ymin, ymax = ymax, group = 1),
      fill = "#2196F3", alpha = 0.15, inherit.aes = FALSE
    ) +
    geom_ribbon(
      data = charter_avg %>% filter(charter == "N"),
      aes(x = year, ymin = ymin, ymax = ymax, group = 1),
      fill = "#4CAF50", alpha = 0.15, inherit.aes = FALSE
    ) +
    
    geom_line(
      data = charter_avg %>% filter(charter == "Y"),
      aes(x = year, y = avg, group = 1, color = "Charter (Y)"),
      linewidth = 1.2, inherit.aes = FALSE
    ) +
    geom_line(
      data = charter_avg %>% filter(charter == "N"),
      aes(x = year, y = avg, group = 1, color = "Non-Charter (N)"),
      linewidth = 1.2, inherit.aes = FALSE
    ) +
    
    geom_line(
      data = df_targ,
      aes(color = "Target School"),
      linewidth = 1.5
    ) +
    
    geom_hline(
      aes(yintercept = 0.75, linetype = "High Poverty"),
      color = "gray40", linewidth = 0.8
    ) +
    
    scale_color_manual(
      name   = "Legend",
      values = c(
        "Charter (Y)"     = "#2196F3",
        "Non-Charter (N)" = "#4CAF50",
        "Target School"   = "red"
      )
    ) +
    scale_linetype_manual(
      name   = NULL,
      values = c("High Poverty" = "dotted")
    ) +
    scale_x_continuous(breaks = sort(unique(df$year))) +
    
    labs(
      title    = paste(target_sch, "FRPM Eligibility Over Time"),
      subtitle = paste0(y_var, "\n",
                        "Shaded bands show ", ci_level, " around group mean"),
      x        = "Year",
      y        = y_var
    ) +
    theme_minimal()
}


table_cassp <- function(df,
                        sch_code,
                        sch_target,
                        test_id,
                        group_id,
                        y_var) {
  
  df_test <- df %>%
    filter(
      test_id == !!test_id,
      subgroup_id == !!group_id,
      !is.na(.data[[y_var]])
    )
  
  title_text <- if (test_id == 1) {
    paste(sch_target," CAASPP ELA Performance")
  } else if (test_id == 2) {
    paste(sch_target, "CAASPP Math Performance")
  } else {
    "CAASPP Performance"
  }
  
  ## Charter average
  charter_avg <- df_test %>%
    filter(charter == "Y") %>%
    group_by(test_year) %>%
    summarise(
      Charter = mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  ## Public (non-charter) average
  public_avg <- df_test %>%
    filter(charter == "N") %>%
    group_by(test_year) %>%
    summarise(
      Public = mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  ## School of interest
  school_avg <- df_test %>%
    filter(school_code == sch_code) %>%
    group_by(test_year) %>%
    summarise(
      !!sch_target := mean(.data[[y_var]], na.rm = TRUE),
      .groups = "drop"
    )
  
  result_table <- charter_avg %>%
    full_join(public_avg, by = "test_year") %>%
    full_join(school_avg, by = "test_year") %>%
    arrange(test_year)
  
  knitr::kable(
    result_table,
    caption = title_text,
    digits = 1,
    align = "c"
  )
}
