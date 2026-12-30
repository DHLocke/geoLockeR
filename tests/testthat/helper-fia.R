# Small, made-up FIA databases in a temporary folder, so the tests need no
# downloads. The numbers are simple enough to work out by hand.


write_tables <- function(dir, tables) {
  for (name in names(tables)) {
    readr::write_csv(tables[[name]], file.path(dir, paste0(name, ".csv")), na = "")
  }
}

# Two states. Maryland has 4 plots in two strata, and evaluations for 2020 and
# 2024. Delaware has 1 plot.
local_fia <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(fia.dir = dir, ufia.verbose = FALSE, .local_envir = env)
  withr::defer(fia_clear_cache(), envir = env)

  write_tables(dir, list(
    MD_POP_EVAL = data.frame(
      CN = c("1000000000000001", "1000000000000002"), EVALID = c(242001, 242401),
      EVAL_DESCR = c("MD 2020", "MD 2024"), LOCATION_NM = "Maryland", STATECD = 24,
      START_INVYR = c(2014, 2018), END_INVYR = c(2020, 2024)
    ),
    MD_POP_EVAL_TYP = data.frame(
      EVAL_CN = c("1000000000000001", "1000000000000002", "1000000000000002"),
      EVAL_TYP = c("EXPVOL", "EXPVOL", "EXPCURR")
    ),
    MD_POP_ESTN_UNIT = data.frame(
      CN = "21", ESTN_UNIT = 1, ESTN_UNIT_DESCR = "Central", AREA_USED = 1000, P1PNTCNT_EU = 100
    ),
    MD_POP_STRATUM = data.frame(
      CN = c("31", "32", "33"), ESTN_UNIT_CN = "21", EVALID = c(242401, 242401, 242001),
      STRATUMCD = c(1, 2, 1), STRATUM_DESCR = c("Forest", "Other", "All"),
      P1POINTCNT = c(60, 40, 100), P2POINTCNT = c(2, 2, 2), EXPNS = c(300, 200, 500),
      ADJ_FACTOR_SUBP = 1.1, ADJ_FACTOR_MICR = 1.2, ADJ_FACTOR_MACR = 1.3
    ),
    MD_POP_PLOT_STRATUM_ASSGN = data.frame(
      PLT_CN = c("401", "402", "403", "404", "401", "402"),
      STRATUM_CN = c("31", "31", "32", "32", "33", "33"),
      EVALID = c(rep(242401, 4), rep(242001, 2)), UNUSED = 1
    ),
    MD_PLOT = data.frame(
      CN = c("401", "402", "403", "404"), STATECD = 24, UNITCD = 1, COUNTYCD = c(5, 5, 510, 510),
      MEASYEAR = c(2018, 2019, 2021, 2023), MACRO_BREAKPOINT_DIA = c(NA, NA, NA, 24),
      LAT = c(39.29, 39.30, 39.28, 39.31), LON = c(-76.62, -76.60, -76.58, -76.61)
    ),
    MD_COND = data.frame(
      CN = c("501", "502", "503", "504", "505"), PLT_CN = c("401", "401", "402", "403", "404"),
      STATECD = 24, UNITCD = 1, COUNTYCD = c(5, 5, 5, 510, 510), CONDID = c(1, 2, 1, 1, 1),
      COND_STATUS_CD = c(1, 2, 1, 2, 1), CONDPROP_UNADJ = c(0.75, 0.25, 1, 1, 1),
      PROP_BASIS = c("SUBP", "SUBP", "SUBP", NA, "MACR"), OWNGRPCD = 40, FORTYPCD = c(503, NA, 503, NA, 999)
    ),
    MD_TREE = data.frame(
      CN = c("601", "602", "603", "604"), PLT_CN = c("401", "401", "402", "404"),
      STATECD = 24, UNITCD = 1, COUNTYCD = c(5, 5, 5, 510), INVYR = 2020, SUBP = 1, TREE = 1:4,
      CONDID = c(1, 2, 1, 1), STATUSCD = c(1, 1, 2, 1), SPCD = c(802, 316, 802, 316),
      DIA = c(10, 3, 12, 30), TPA_UNADJ = 6, CARBON_AG = c(100, 10, 200, 900)
    ),
    MD_COUNTY = data.frame(STATECD = 24, UNITCD = 1, COUNTYCD = c(5, 510), COUNTYNM = c("Baltimore", "Baltimore city")),

    DE_POP_EVAL = data.frame(
      CN = "1", EVALID = 102401, EVAL_DESCR = "DE 2024", LOCATION_NM = "Delaware", STATECD = 10,
      START_INVYR = 2018, END_INVYR = 2024
    ),
    DE_POP_EVAL_TYP = data.frame(EVAL_CN = "1", EVAL_TYP = "EXPVOL"),
    DE_POP_PLOT_STRATUM_ASSGN = data.frame(PLT_CN = "901", STRATUM_CN = "91", EVALID = 102401),
    # MACRO_BREAKPOINT_DIA is text here, but a number in Maryland
    DE_PLOT = data.frame(CN = "901", STATECD = 10, MEASYEAR = 2022, MACRO_BREAKPOINT_DIA = "none"),

    REF_SPECIES = data.frame(
      SPCD = c(802, 316), COMMON_NAME = c("white oak", "red maple"),
      SCIENTIFIC_NAME = c("Quercus alba", "Acer rubrum"), GENUS = c("Quercus", "Acer")
    ),
    REF_FOREST_TYPE = data.frame(VALUE = 503, MEANING = "White oak / red oak / hickory")
  ))
  dir
}

# One city with 3 plots in one stratum, inside a state's urban areas
local_ufia <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  withr::local_options(ufia.dir = dir, ufia.verbose = FALSE, .local_envir = env)
  withr::defer(ufia_clear_cache(), envir = env)

  evalids <- c("CityMD2020Curr", "CityMD2024Cur", "CityMD2024All", "MDUrbanAreas2024Curr")
  write_tables(dir, list(
    POP_STRATUM_CALC = data.frame(
      CN = c("11", "12", "13", "14"), EVALID = evalids, EVAL_NAME = evalids, EVAL_GRP_NAME = "group",
      REPORT_YEAR = c(2020, 2024, 2024, 2024), POPULATION_NAME = c(rep("City", 3), "State"),
      POPULATION_ACRES = 300, EVAL_DESCRIPTION = "made up", ESTN_UNIT_NAME = "unit",
      ESTN_UNIT_ACRES = 300, STRATUM_NAME = "all", STRATUM_LABEL = "All", STRATUM_ACRES = 300,
      STRATUM_PLOT_COUNT = 3, EXPNS = 100, STRATUM_WEIGHT = 1,
      STRATUM_SUBPLOT_ADJ_FACTOR = 1.5, STRATUM_MICROPLOT_ADJ_FACTOR = 2
    ),
    ID_PLOT_STRAT_CALC_ASSGN = data.frame(
      CN = as.character(1:11),
      PLT_CN = c("1", "2", "1", "2", "3", "1", "2", "3", "1", "2", "3"),
      PSC_CN = c("11", "11", "12", "12", "12", "13", "13", "13", "14", "14", "14")
    ),
    ID_PLOT = data.frame(
      CN = c("1", "2", "3"), PLOTID = 1:3, VISIT_NBR = 1, STATECD = 24, UNITCD = 1, COUNTYCD = 510,
      MEAS_YEAR = c(2017, 2019, 2023), PLOT_STATUS_CD = 1,
      LAT = c(39.29, 39.30, 39.28), LON = c(-76.62, -76.60, -76.58)
    ),
    ID_COND = data.frame(
      CN = c("51", "52", "53"), PLT_CN = c("1", "2", "3"), CONDID = 1, COND_STATUS_CD = c(1, 2, 2),
      FIA_LANDUSE = 1, ITREE_LANDUSE = 1, OWNGRPCD = c("40.0", "40.0", "10.0")
    ),
    ID_SUBP_COND = data.frame(
      CN = as.character(71:74), PLT_CN = c("1", "2", "3", "1"), CND_CN = c("51", "52", "53", "51"),
      SUBP = c(1, 1, 1, 11), CONDID = 1, CONDPROP_UNADJ = 1, PCT_TREE_COVER = c(80, 10, 0, NA)
    ),
    ID_MOTHER_TREE = data.frame(
      CN = c("81", "82"), PLT_CN = c("1", "2"), CND_CN = c("51", "52"), SUBP = c(1, 11),
      STATUSCD = 1, SPCD = c(802, 316), TPA_UNADJ = c(6, 75), IS_STREET_TREE = c(0, 1),
      IS_PLANTED = c(1, 9), IS_MAINTAINED_AREA = 1, NBR_STEMS = c(2, 1)
    ),
    ID_TREE = data.frame(
      CN = c("91", "92", "93"), PLT_CN = c("1", "1", "2"), CND_CN = c("51", "51", "52"),
      MTRE_CN = c("81", "81", "82"), SUBP = c(1, 1, 11), STATUSCD = 1, SPCD = c(802, 802, 316),
      DIA = c(10, 6, 2), TPA_UNADJ = c(6, 6, 75), CARBON_AG = c(100, 50, 1)
    ),
    POP_ATTRIBUTE = data.frame(
      NAME = c("Aboveground carbon", "Area"), UNIT = c("tons", "acres"), DOMAIN_TYPE = c("TREE", "COND"),
      EST_GROUP = "g", ADJUSTMENT_EXPRESSION = "adj", REQUIRED_SAMPLE_CONSTRAINT = "none", PCALC_CN = c("1", "2")
    ),
    POP_CALCULATION = data.frame(
      CN = c("1", "2"), NAME = c("carbon", "area"), EXPRESSION = c("tre.CARBON_AG", "spcnd.CONDPROP_UNADJ"),
      WHERE_CLAUSE = c("tre.STATUSCD = 1", NA)
    ),
    REF_COUNTY = data.frame(STATECD = 24, UNITCD = 1, COUNTYCD = 510, COUNTYNM = "Baltimore city"),
    REF_SPECIES = data.frame(
      SPCD = c(802, 316), COMMON_NAME = c("white oak", "red maple"),
      SCIENTIFIC_NAME = c("Quercus alba", "Acer rubrum"), GENUS = c("Quercus", "Acer")
    )
  ))
  refs <- c(
    "PLOT_STATUS", "CONDITION_SAMPLING_STATUS", "FIA_LANDUSE", "ITREE_LANDUSE", "TREE_STATUS",
    "NO_YES", "TREE_PLANTED", "SEEDLING_PLANTED", "SEEDLING_MAINTAINED_AREA"
  )
  for (ref in refs) {
    write_tables(dir, rlang::set_names(
      list(data.frame(VALUE = 0:2, MEANING = paste(ref, 0:2))), paste0("REF_", ref)
    ))
  }
  write_tables(dir, list(REF_OWNER_GROUP = data.frame(VALUE = c(10, 40), MEANING = c("Public", "Private"))))
  dir
}
