#' Which reference table explains each Urban FIA and FIA code
#'
#' The code columns that [ufia_decode()] and [fia_decode()] add labels to, and where the labels come from. Give either function your own version to label other columns.
#'
#' @format a tibble with one row per code column:
#' * code_col: the column with the codes, such as SPCD
#' * ref_table: the reference table that explains them, such as REF_SPECIES
#' * ref_key: the column of the reference table that has the codes
#'
#' @details
#' Some urban codes are in the user guide, but their reference tables are not in the CSVs, so they are not labeled: DMG_* (REF_ABSENT_PRESENT), LAND_COVER_CLASS_CD (REF_LAND_COVER_CLASS), and UTILCLCD (REF_UTILIZATION_CLASS).
#'
#' @references
#' Urban FIADB user guide v13.0, chapter 5. FIADB user guide v9.4, sections 2.5.15 (FORTYPCD), 3.1.16 (SPCD), and 11.3 (REF_FOREST_TYPE).
#'
#' @inheritSection fia_get FIA user guides
#' @seealso [ufia_decode()] and [fia_decode()]
#' @examples
#' ufia_ref_map
#' fia_ref_map
#' @order 2
#' @export
fia_ref_map <- tibble::tribble(
  ~code_col,  ~ref_table,          ~ref_key,
  'SPCD',     'REF_SPECIES',       'SPCD',
  'SPGRPCD',  'REF_SPECIES_GROUP', 'SPGRPCD',
  'FORTYPCD', 'REF_FOREST_TYPE',   'VALUE',
  'FLDTYPCD', 'REF_FOREST_TYPE',   'VALUE'
)

#' @rdname fia_ref_map
#' @order 1
#' @export
ufia_ref_map <- tibble::tribble(
  ~code_col,                      ~ref_table,                        ~ref_key,
  'PLOT_STATUS_CD',               'REF_PLOT_STATUS',                 'VALUE',
  'PLOT_NONSAMPLE_REASN_CD',      'REF_PLOT_NONSAMPLE_REASON',       'VALUE',
  'KINDCD',                       'REF_SAMPLE_KIND',                 'VALUE',
  'SAMPLE_METHOD_CD',             'REF_SAMPLE_METHOD_CD',            'VALUE',
  'ROAD_DIST_CD',                 'REF_HORIZ_DIST_IMPRVD_ROAD',      'VALUE',
  'WATER_CD',                     'REF_WATER_ON_PLOT',               'VALUE',
  'SUBP_STATUS_CD',               'REF_SUBPLOT_STATUS',              'VALUE',
  'SUBP_NONSAMPLE_REASN_CD',      'REF_SUBPLOT_NONSAMPLE_REASON',    'VALUE',
  'COND_STATUS_CD',               'REF_CONDITION_SAMPLING_STATUS',   'VALUE',
  'COND_NONSAMPLE_REASN_CD',      'REF_CONDITION_NONSAMPLE_REASON',  'VALUE',
  'FIA_LANDUSE',                  'REF_FIA_LANDUSE',                 'VALUE',
  'ITREE_LANDUSE',                'REF_ITREE_LANDUSE',               'VALUE',
  'RESERVCD',                     'REF_RESERVED_STATUS',             'VALUE',
  'OWNGRPCD',                     'REF_OWNER_GROUP',                 'VALUE',
  'OWNCD',                        'REF_OWNER_CLASS',                 'VALUE',
  'PHYSCLCD',                     'REF_PHYSIOGRAPHIC_CLASS',         'VALUE',
  'STDORGCD',                     'REF_REGENERATION_STATUS',         'VALUE',
  'FLDTYPCD',                     'REF_FOREST_TYPE',                 'VALUE',
  'FLDSZCD',                      'REF_STAND_SIZE_CLASS',            'VALUE',
  'MAPDEN',                       'REF_TREE_DENSITY',                'VALUE',
  'CANOPY_CVR_SAMPLE_METHOD_CD',  'REF_CANOPY_COVER_SAMPLE_METHOD',  'VALUE',
  'PRODUCTIVITY_STATUS',          'REF_PRODUCTIVITY_STATUS',         'VALUE',
  'COND_SITECLASS_FLD',           'REF_SITE_CLASS_CODE',             'VALUE',
  'SITE_CLASS_CD',                'REF_SITE_CLASS_CODE',             'VALUE',
  'COVER_CLASS',                  'REF_COVER_CLASS',                 'VALUE',
  'FOREST_COND_STATUS_CHANGE_CD', 'REF_FOREST_LAND_COND_STAT_CHG',   'VALUE',
  'DISTURBANCE_CD1',              'REF_DISTURBANCE',                 'VALUE',
  'DISTURBANCE_CD2',              'REF_DISTURBANCE',                 'VALUE',
  'DISTURBANCE_CD3',              'REF_DISTURBANCE',                 'VALUE',
  'TREATMENT_CD1',                'REF_TREATMENT',                   'VALUE',
  'TREATMENT_CD2',                'REF_TREATMENT',                   'VALUE',
  'TREATMENT_CD3',                'REF_TREATMENT',                   'VALUE',
  'AFFORESTATION_CD',             'REF_NO_YES',                      'VALUE',
  'PREV_AFFORESTATION_CD',        'REF_NO_YES',                      'VALUE',
  'CHAINING_CD',                  'REF_NO_YES',                      'VALUE',
  'STATUSCD',                     'REF_TREE_STATUS',                 'VALUE',
  'TREECLCD',                     'REF_TREE_CLASS',                  'VALUE',
  'STANDING_DEAD_CD',             'REF_NO_YES',                      'VALUE',
  'MORTALITY_CD',                 'REF_NO_YES',                      'VALUE',
  'IS_STREET_TREE',               'REF_NO_YES',                      'VALUE',
  'IS_RIPARIAN',                  'REF_NO_YES',                      'VALUE',
  'IS_PLANTED',                   'REF_TREE_PLANTED',                'VALUE',  # REF_SEEDLING_PLANTED for ID_SEEDLING
  'IS_MAINTAINED_AREA',           'REF_SEEDLING_MAINTAINED_AREA',    'VALUE',
  'DIACHECK',                     'REF_DIA_CHECK',                   'VALUE',
  'HTCD',                         'REF_LENGTH_METHOD',               'VALUE',
  'ABNORMAL_STEM_TERMINATION',    'REF_ABNORMAL_TERMINATION',        'VALUE',
  'RECONCILECD',                  'REF_RECONCILE',                   'VALUE',
  'BOLE_STUMP_REMOVED',           'REF_BOLE_STUMP_REMOVED',          'VALUE',
  'FIELD_PREV_STATUS_CD',         'REF_PREV_TREE_STATUS',            'VALUE',
  'CROWN_CLASS_CD',               'REF_CROWN_CLASS',                 'VALUE',
  'CROWN_LIGHT_EXPOSURE',         'REF_CROWN_LIGHT_EXPOSURE',        'VALUE',
  'CROWN_DIEBACK_CD',             'REF_PERCENT_CLASS_CODE',          'VALUE',
  'CAUSE_OF_DEATH',               'REF_CAUSE_OF_DEATH',              'VALUE',
  'DECAYCD',                      'REF_DECAY_CLASS',                 'VALUE',
  'DAMAGE_AGENT_1',               'REF_DAMAGE_AGENT',                'CODE',
  'DAMAGE_AGENT_2',               'REF_DAMAGE_AGENT',                'CODE',
  'DAMAGE_AGENT_3',               'REF_DAMAGE_AGENT',                'CODE',
  'SPCD',                         'REF_SPECIES',                     'SPCD',
  'SPGRPCD',                      'REF_SPECIES_GROUP',               'SPGRPCD'
)
