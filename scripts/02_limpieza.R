# ==========================================
# PROYECTO FINAL - MINERIA DE DATOS
# 02. Limpieza y preparacion de datos
# ==========================================


source("scripts/01_importacion.R")
dim(datos)

colnames(datos) <- c(
  "fecha_corte",
  "vigencia",
  "tipo_cambio",
  "bisa_n", "bisa_monto",
  "credito_n", "credito_monto",
  "argentina_n", "argentina_monto",
  "economico_n", "economico_monto",
  "fie_n", "fie_monto",
  "fortaleza_n", "fortaleza_monto",
  "ganadero_n", "ganadero_monto",
  "mercantil_n", "mercantil_monto",
  "bnb_n", "bnb_monto",
  "prodem_n", "prodem_monto",
  "comunidad_n", "comunidad_monto",
  "ecofuturo_n", "ecofuturo_monto",
  "solidario_n", "solidario_monto",
  "union_n", "union_monto",
  "total_n", "total_monto"
)


names(datos)
View(datos)


unique(datos$tipo_cambio[
  !grepl("^[0-9]+,[0-9]+$", datos$tipo_cambio)
])


# Separar los registros del TCO

datos_tco <- datos %>%
  filter(tipo_cambio == "TCO")

# Separar los registros de totales

datos_totales <- datos %>%
  filter(tipo_cambio == "TOTAL")

# Conservar las operaciones cambiarias

datos_operaciones <- datos %>%
  filter(tipo_cambio != "TOTAL",
         tipo_cambio != "TCO")

dim(datos_operaciones)

dim(datos_totales)

dim(datos_tco)

nrow(datos_operaciones) +
  nrow(datos_totales) +
  nrow(datos_tco)

View(datos_tco)

View(datos_totales)

View(datos_operaciones)

# Seleccionar variables del TCO

tco <- datos_tco %>%
  select(fecha_corte, vigencia, bisa_n)

tco <- tco %>%
  rename(tco_oficial = bisa_n)

View(tco)

# Eliminar caracteres especiales

datos_operaciones <- datos_operaciones %>%
  mutate(across(
    -c(fecha_corte, vigencia),
    ~ gsub('[="]', "", .x)
  ))

View(datos_operaciones)

# Cantidad de guiones por columna

colSums(datos_operaciones == "-", na.rm = TRUE)

# Cantidad de valores faltantes por columna

colSums(is.na(datos_operaciones))


tco <- tco %>%
  mutate(
    fecha_corte = as.Date(fecha_corte),
    tco_oficial = as.numeric(gsub(",", ".", tco_oficial))
  )

str(tco)
summary(tco)


ggplot(tco, aes(x = fecha_corte, y = tco_oficial)) +
  geom_line(color = "steelblue", linewidth = 1) +
  labs(
    title = "Evolución del Tipo de Cambio Oficial",
    subtitle = "Junio - diciembre de 2026",
    x = "Fecha de corte",
    y = "Tipo de cambio (Bs/USD)",
    caption = "Fuente: Banco Central de Bolivia"
  ) +
  theme_minimal()

# Cantidad de guiones por variable

colSums(datos_operaciones == "-", na.rm = TRUE)

# Cantidad de valores faltantes por variable

colSums(is.na(datos_operaciones))

resumen_limpieza <- data.frame(
  variable = names(datos_operaciones),
  guiones = colSums(datos_operaciones == "-", na.rm = TRUE),
  faltantes = colSums(is.na(datos_operaciones))
)

View(resumen_limpieza)

inconsistencias_bisa <- datos_operaciones %>%
  filter(bisa_n != "-", bisa_monto == "-") %>%
  select(fecha_corte, tipo_cambio, bisa_n, bisa_monto)

View(inconsistencias_bisa)


inconsistencias_credito <- datos_operaciones %>%
  filter(credito_n != "-", credito_monto == "-") %>%
  select(fecha_corte, tipo_cambio, credito_n, credito_monto)

View(inconsistencias_credito)


inconsistencias_bnb <- datos_operaciones %>%
  filter(bnb_n != "-", bnb_monto == "-") %>%
  select(fecha_corte, tipo_cambio, bnb_n, bnb_monto)

View(inconsistencias_bnb)


# Transformacion de formato ancho a largo

datos_largos <- datos_operaciones %>%
  select(-total_n, -total_monto) %>%
  pivot_longer(
    cols = -c(fecha_corte, vigencia, tipo_cambio),
    names_to = c("banco", ".value"),
    names_sep = "_"
  )

View(datos_largos)
dim(datos_largos)


inconsistencias <- datos_largos %>%
  filter(
    (n != "-" & monto == "-") |
      (n == "-" & monto != "-")
  )

View(inconsistencias)


inconsistencias %>%
  count(banco)

# Clasificacion de los registros

datos_largos <- datos_largos %>%
  mutate(
    estado = case_when(
      n == "-" & monto == "-" ~ "Sin operaciones",
      n != "-" & monto != "-" ~ "Completo",
      TRUE ~ "Inconsistente"
    )
  )
datos_largos %>%
  count(estado)


datos_largos %>%
  count(estado) %>%
  mutate(porcentaje = round(n / sum(n) * 100, 2))

# Conservar registros con actividad reportada

datos_activos <- datos_largos %>%
  filter(estado != "Sin operaciones")

dim(datos_activos)
View(datos_activos)

# Conversion de tipos de datos

datos_activos <- datos_activos %>%
  mutate(
    fecha_corte = as.Date(fecha_corte),
    
    tipo_cambio = parse_number(
      tipo_cambio,
      locale = locale(decimal_mark = ",",
                      grouping_mark = ".")
    ),
    
    n = parse_number(
      n,
      na = c("", "-"),
      locale = locale(decimal_mark = ",",
                      grouping_mark = ".")
    ),
    
    monto = parse_number(
      monto,
      na = c("", "-"),
      locale = locale(decimal_mark = ",",
                      grouping_mark = ".")
    )
  )
str(datos_activos)

summary(datos_activos)

colSums(is.na(datos_activos))

View(datos_activos)


# Totales de la base procesada

total_calculado <- datos_activos %>%
  summarise(
    transacciones = sum(n),
    monto_usd = sum(monto, na.rm = TRUE),
    registros_faltantes = sum(is.na(monto))
  )

View(total_calculado)

# Seleccionar los totales publicados

totales_bcb <- datos_totales %>%
  select(fecha_corte, total_n, total_monto)

totales_bcb <- totales_bcb %>%
  mutate(
    across(
      c(total_n, total_monto),
      ~ gsub('[="]', "", .x)
    )
  )


totales_bcb <- totales_bcb %>%
  mutate(
    fecha_corte = as.Date(fecha_corte),
    
    total_n = parse_number(
      total_n,
      locale = locale(decimal_mark = ",",
                      grouping_mark = ".")
    ),
    
    total_monto = parse_number(
      total_monto,
      locale = locale(decimal_mark = ",",
                      grouping_mark = ".")
    )
  )

View(totales_bcb)

# Calcular totales diarios

totales_calculados <- datos_activos %>%
  group_by(fecha_corte) %>%
  summarise(
    n_calculado = sum(n),
    monto_calculado = sum(monto, na.rm = TRUE),
    montos_faltantes = sum(is.na(monto)),
    .groups = "drop"
  )

View(totales_calculados)

# Conciliacion de datos

validacion <- totales_bcb %>%
  left_join(totales_calculados, by = "fecha_corte") %>%
  mutate(
    diferencia_n = total_n - n_calculado,
    diferencia_monto = round(
      total_monto - monto_calculado, 2
    )
  )

View(validacion)


# Identificar fechas con diferencias

diferencias <- validacion %>%
  filter(
    diferencia_n != 0 |
      diferencia_monto != 0 |
      is.na(diferencia_n) |
      is.na(diferencia_monto)
  )

View(diferencias)

dim(diferencias)

###VER LAS DIFERENCIAS MONETARIAS 


revision_diferencias <- diferencias %>%
  select(
    fecha_corte,
    montos_faltantes,
    diferencia_n,
    diferencia_monto
  )

View(revision_diferencias)

summary(validacion$diferencia_monto)

resumen_validacion <- validacion %>%
  summarise(
    diferencia_maxima = max(abs(diferencia_monto)),
    diferencia_acumulada = sum(abs(diferencia_monto)),
    diferencia_neta = sum(diferencia_monto)
  )

View(resumen_validacion)

validacion %>%
  summarise(
    diferencia_porcentual =
      sum(abs(diferencia_monto)) /
      sum(total_monto) * 100
  )

validacion %>%
  filter(montos_faltantes > 0) %>%
  select(
    fecha_corte,
    montos_faltantes,
    diferencia_monto
  ) %>%
  View()
