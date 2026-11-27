-- =====================================================================
-- V3: índices de rendimiento (solo agrega índices; no modifica datos)
-- =====================================================================

-- Búsquedas por rango de fechas sin filtrar por médico, paciente o estado:
--   * listado administrativo de citas (ordenado por fecha, con filtros opcionales);
--   * histórico mensual del dashboard.
-- Los índices existentes empiezan por doctor_id, patient_id o status y no sirven para estos casos.
CREATE INDEX ix_appointments_start ON appointments (start_at);
