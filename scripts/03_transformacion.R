# PROYECTO FINAL - MINERIA DE DATOS
# 03. Transformacion y construccion de variables

source("scripts/02_limpieza.R")

# Construccion de la base banco-dia

datos_banco_dia <- datos_activos %>%
  group_by(banco, fecha_corte) %>%
  summarise(
    transacciones = sum(n),
    volumen_usd = sum(monto, na.rm = TRUE),
    tc_min = min(tipo_cambio),
    tc_max = max(tipo_cambio),
    tc_promedio = mean(tipo_cambio),
    cotizaciones = n_distinct(tipo_cambio),
    montos_faltantes = sum(is.na(monto)),
    .groups = "drop"
  )

View(datos_banco_dia)
dim(datos_banco_dia)

datos_banco_dia <- datos_banco_dia %>%
  mutate(
    tc_rango = tc_max - tc_min
  )

View(datos_banco_dia)

dim(datos_banco_dia)

summary(datos_banco_dia)

# Construccion de indicadores ponderados

indicadores <- datos_activos %>%
  group_by(banco, fecha_corte) %>%
  summarise(
    tc_ponderado = weighted.mean(
      tipo_cambio,
      monto,
      na.rm = TRUE
    ),
    transacciones_con_monto = sum(n[!is.na(monto)]),
    .groups = "drop"
  )

View(indicadores)

dispersion <- datos_activos %>%
  group_by(banco, fecha_corte) %>%
  summarise(
    tc_desviacion = ifelse(
      n() > 1,
      sd(tipo_cambio),
      0
    ),
    .groups = "drop"
  )

View(dispersion)


datos_banco_dia <- datos_banco_dia %>%
  left_join(
    indicadores,
    by = c("banco", "fecha_corte")
  ) %>%
  left_join(
    dispersion,
    by = c("banco", "fecha_corte")
  )

datos_banco_dia <- datos_banco_dia %>%
  mutate(
    monto_promedio = ifelse(
      transacciones_con_monto > 0,
      volumen_usd / transacciones_con_monto,
      NA_real_
    )
  )

datos_banco_dia <- datos_banco_dia %>%
  left_join(
    tco %>% select(fecha_corte, tco_oficial),
    by = "fecha_corte"
  )

datos_banco_dia <- datos_banco_dia %>%
  mutate(
    diferencial_tco = tc_ponderado - tco_oficial,
    diferencial_pct = (tc_ponderado / tco_oficial - 1) * 100
  )

View(datos_banco_dia)

dim(datos_banco_dia)

summary(datos_banco_dia)

colSums(is.na(datos_banco_dia))


# Revision de valores faltantes

revision_na <- datos_banco_dia %>%
  filter(is.na(tc_ponderado)) %>%
  select(
    banco,
    fecha_corte,
    transacciones,
    volumen_usd,
    montos_faltantes,
    tc_promedio,
    tc_ponderado
  )

View(revision_na)

# Correccion del promedio ponderado

ponderados_corregidos <- datos_activos %>%
  group_by(banco, fecha_corte) %>%
  summarise(
    tc_ponderado = if (
      sum(monto, na.rm = TRUE) > 0
    ) {
      weighted.mean(
        tipo_cambio[!is.na(monto)],
        monto[!is.na(monto)]
      )
    } else {
      NA_real_
    },
    .groups = "drop"
  )
datos_banco_dia <- datos_banco_dia %>%
  select(-tc_ponderado) %>%
  left_join(
    ponderados_corregidos,
    by = c("banco", "fecha_corte")
  ) %>%
  mutate(
    diferencial_tco = tc_ponderado - tco_oficial,
    diferencial_pct =
      (tc_ponderado / tco_oficial - 1) * 100
  )

colSums(is.na(datos_banco_dia))

# Participacion en el volumen diario reportado

datos_banco_dia <- datos_banco_dia %>%
  group_by(fecha_corte) %>%
  mutate(
    participacion = volumen_usd /
      sum(volumen_usd) * 100
  ) %>%
  ungroup()

validacion_participacion <- datos_banco_dia %>%
  group_by(fecha_corte) %>%
  summarise(
    total_participacion = sum(participacion),
    .groups = "drop"
  )

summary(validacion_participacion$total_participacion)

dim(datos_banco_dia)

colSums(is.na(datos_banco_dia))

summary(datos_banco_dia$participacion)

# Guardar bases de datos procesadas

write_csv(
  datos_banco_dia,
  "datos/procesados/datos_banco_dia.csv"
)

write_csv(
  datos_activos,
  "datos/procesados/datos_activos.csv"
)

write_csv(
  tco,
  "datos/procesados/tco.csv"
)

write_csv(
  validacion,
  "datos/procesados/validacion.csv"
)

list.files("datos/procesados")
