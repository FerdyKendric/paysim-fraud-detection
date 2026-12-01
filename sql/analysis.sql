-- Cree une synthese des alertes et de la performance globale sur la periode test.
CREATE OR REPLACE VIEW workspace.default.vw_fraud_summary AS
SELECT
  COUNT(*) AS transactions_evaluees,
  SUM(fraude_reelle) AS fraudes_reelles,
  SUM(alerte) AS alertes,
  SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END) AS fraudes_detectees,
  SUM(CASE WHEN alerte = 1 AND fraude_reelle = 0 THEN 1 ELSE 0 END) AS fausses_alertes,
  SUM(CASE WHEN alerte = 0 AND fraude_reelle = 1 THEN 1 ELSE 0 END) AS fraudes_manquees,
  ROUND(
    100.0 * SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(alerte), 0), 2
  ) AS precision_pct,
  ROUND(
    100.0 * SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(fraude_reelle), 0), 2
  ) AS rappel_pct
FROM workspace.default.fraud_predictions_test;

-- Consulte les indicateurs globaux.
SELECT * FROM workspace.default.vw_fraud_summary;

-- Cree la synthese par type de transaction.
CREATE OR REPLACE VIEW workspace.default.vw_fraud_performance_by_type AS
SELECT
  type,
  COUNT(*) AS transactions,
  SUM(fraude_reelle) AS fraudes_reelles,
  SUM(alerte) AS alertes,
  SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END) AS fraudes_detectees,
  SUM(CASE WHEN alerte = 1 AND fraude_reelle = 0 THEN 1 ELSE 0 END) AS fausses_alertes,
  SUM(CASE WHEN alerte = 0 AND fraude_reelle = 1 THEN 1 ELSE 0 END) AS fraudes_manquees,
  ROUND(
    100.0 * SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(alerte), 0), 2
  ) AS precision_pct,
  ROUND(
    100.0 * SUM(CASE WHEN alerte = 1 AND fraude_reelle = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(fraude_reelle), 0), 2
  ) AS rappel_pct
FROM workspace.default.fraud_predictions_test
GROUP BY type;

-- Consulte la synthese par type pour alimenter les visualisations.
SELECT *
FROM workspace.default.vw_fraud_performance_by_type
ORDER BY fausses_alertes DESC;
