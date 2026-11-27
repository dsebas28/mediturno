package com.mediturno.administration.service;

import com.mediturno.administration.dto.AdminDtos.DashboardResponse;
import com.mediturno.administration.dto.AdminDtos.MonthlyStat;
import com.mediturno.administration.dto.AdminDtos.SpecialtyStat;
import com.mediturno.administration.dto.AdminDtos.Totals;
import com.mediturno.config.AppProperties;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.TextStyle;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Indicadores del panel administrativo. Las agregaciones se hacen en PostgreSQL (una consulta por
 * indicador) en lugar de cargar entidades en memoria.
 */
@Service
@RequiredArgsConstructor
public class AdminDashboardService {

    private static final Locale ES_CO = Locale.forLanguageTag("es-CO");

    private final NamedParameterJdbcTemplate jdbc;
    private final AppProperties appProperties;
    private final Clock clock;

    @Transactional(readOnly = true)
    public DashboardResponse dashboard() {
        ZoneId zone = ZoneId.of(appProperties.timezone());
        Instant now = clock.instant();
        LocalDate today = LocalDate.now(clock.withZone(zone));
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("tz", zone.getId())
                .addValue("now", Timestamp.from(now))
                .addValue("dayStart", Timestamp.from(today.atStartOfDay(zone).toInstant()))
                .addValue("dayEnd", Timestamp.from(today.plusDays(1).atStartOfDay(zone).toInstant()));

        Totals totals = jdbc.queryForObject("""
                SELECT (SELECT count(*) FROM patients p JOIN users u ON u.id = p.user_id WHERE u.deleted_at IS NULL) AS patients,
                       (SELECT count(*) FROM doctors WHERE active)                                                  AS doctors,
                       (SELECT count(*) FROM specialties WHERE active)                                              AS specialties,
                       (SELECT count(*) FROM appointments)                                                          AS appointments
                """, params, (rs, i) -> new Totals(rs.getLong("patients"), rs.getLong("doctors"),
                rs.getLong("specialties"), rs.getLong("appointments")));

        Long today_ = jdbc.queryForObject("""
                SELECT count(*) FROM appointments
                WHERE start_at >= :dayStart AND start_at < :dayEnd AND status IN ('PENDING', 'CONFIRMED', 'COMPLETED')
                """, params, Long.class);

        Map<String, Long> byStatus = new LinkedHashMap<>();
        for (String s : List.of("PENDING", "CONFIRMED", "COMPLETED", "CANCELLED", "NO_SHOW")) {
            byStatus.put(s, 0L);
        }
        jdbc.query("SELECT status, count(*) AS n FROM appointments GROUP BY status", params,
                rs -> {
                    byStatus.put(rs.getString("status"), rs.getLong("n"));
                });

        // Últimos 6 meses (incluido el actual) en hora local; los meses sin citas aparecen en cero.
        // La unión compara start_at contra el rango [inicio, fin) de cada mes (convertido a UTC), así
        // PostgreSQL usa ix_appointments_start en lugar de calcular date_trunc sobre todas las citas.
        List<MonthlyStat> monthly = jdbc.query("""
                SELECT to_char(m, 'YYYY-MM') AS month,
                       count(a.id)                                         AS total,
                       count(a.id) FILTER (WHERE a.status = 'COMPLETED')   AS completed,
                       count(a.id) FILTER (WHERE a.status = 'CANCELLED')   AS cancelled
                FROM generate_series(
                        date_trunc('month', CAST(:now AS timestamptz) AT TIME ZONE :tz) - interval '5 months',
                        date_trunc('month', CAST(:now AS timestamptz) AT TIME ZONE :tz),
                        interval '1 month') AS m
                LEFT JOIN appointments a
                       ON a.start_at >= (m AT TIME ZONE :tz)
                      AND a.start_at <  ((m + interval '1 month') AT TIME ZONE :tz)
                GROUP BY m
                ORDER BY m
                """, params, (rs, i) -> {
                    YearMonth ym = YearMonth.parse(rs.getString("month"));
                    String label = ym.getMonth().getDisplayName(TextStyle.SHORT, ES_CO).replace(".", "");
                    return new MonthlyStat(rs.getString("month"), label, rs.getLong("total"),
                            rs.getLong("completed"), rs.getLong("cancelled"));
                });

        List<SpecialtyStat> top = jdbc.query("""
                SELECT s.name, count(a.id) AS n
                FROM appointments a JOIN specialties s ON s.id = a.specialty_id
                WHERE a.status <> 'CANCELLED'
                GROUP BY s.name
                ORDER BY n DESC, s.name
                LIMIT 5
                """, params, (rs, i) -> new SpecialtyStat(rs.getString("name"), rs.getLong("n")));

        return new DashboardResponse(totals, today_ == null ? 0 : today_, byStatus, monthly, top);
    }
}
