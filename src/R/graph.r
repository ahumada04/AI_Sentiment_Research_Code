# install.packages("dotenv")
library(dotenv)
source("src/R/plot_util.r")

dotenv::load_dot_env("codes.env")
df_cassp_s1 = read.csv("data/cleaned/cassp_sch1.csv")
df_frpm_s1 = read.csv("data/cleaned/frpm_sch1.csv", check.names = FALSE)
code_s1 = Sys.getenv("school1_code")

df_cassp_s2 = read.csv("data/cleaned/cassp_sch2.csv")
df_frpm_s2 = read.csv("data/cleaned/frpm_sch2.csv", check.names = FALSE)
code_s2 = Sys.getenv("school2_code")

plot_cassp(df=df_cassp_s1, sch_code=code_s1, target_sch="School 1",
           test_id = 1, category = "all", 
           y_var = "percentage_standard_met_and_above")
table_cassp(
  df = df_cassp_s1, sch_code = code_s1, sch_target="School1",
  test_id = 1, group_id = 1, y_var = "percentage_standard_met_and_above")

plot_cassp(df=df_cassp_s1, sch_code=code_s1, target_sch="School 1",
           test_id = 2, category = "all", 
           y_var = "percentage_standard_met_and_above")
table_cassp(
  df = df_cassp_s1, sch_code = code_s1, sch_target="School1",
  test_id = 2, group_id = 1, y_var = "percentage_standard_met_and_above")

plot_frpm(df=df_frpm_s1, sch_code=code_s1, target_sch="School 1")

plot_cassp(df=df_cassp_s2, sch_code=code_s2, target_sch="School 2",
           test_id = 1, category = "all", 
           y_var = "percentage_standard_met_and_above")
table_cassp(
  df = df_cassp_s2, sch_code = code_s2, sch_target="School2",
  test_id = 1, group_id = 1, y_var = "percentage_standard_met_and_above")

plot_cassp(df=df_cassp_s2, sch_code=code_s2, target_sch="School 2",
           test_id = 2, category = "all", 
           y_var = "percentage_standard_met_and_above")
table_cassp(
  df = df_cassp_s2, sch_code = code_s2, sch_target="School2",
  test_id = 2, group_id = 1, y_var = "percentage_standard_met_and_above")

plot_frpm(df=df_frpm_s2, sch_code=code_s2, target_sch="School 2")

