# PROYECTO FINAL - MINERIA DE DATOS
# 04. Analisis exploratorio de datos

library(tidyverse)
install.packages("corrplot")
library(corrplot)
datos_banco_dia <- read_csv(
  "datos/procesados/datos_banco_dia.csv"
)

# Resumen de operaciones por banco

resumen_bancos <- datos_banco_dia %>%
  group_by(banco) %>%
  summarise(
    dias_activos = n(),
    total_transacciones = sum(transacciones),
    total_volumen = sum(volumen_usd),
    promedio_diario = mean(volumen_usd),
    participacion_media = mean(participacion),
    .groups = "drop"
  ) %>%
  arrange(desc(total_volumen))

View(resumen_bancos)

ggplot(
  resumen_bancos,
  aes(
    x = reorder(banco, total_volumen),
    y = total_volumen / 1000000
  )
) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(
    title = "Volumen acumulado de operaciones por banco",
    subtitle = "Junio - diciembre de 2026",
    x = "Entidad bancaria",
    y = "Millones de USD",
    caption = "Fuente: Banco Central de Bolivia"
  ) +
  theme_minimal()

ggplot(datos_banco_dia, aes(x = volumen_usd)) +
  geom_histogram(
    bins = 40,
    fill = "steelblue",
    color = "white"
  ) +
  labs(
    title = "Distribución del volumen diario por banco",
    x = "Volumen en USD",
    y = "Frecuencia"
  ) +
  theme_minimal()

resumen_bancos <- resumen_bancos %>%
  mutate(
    participacion_total = total_volumen /
      sum(total_volumen) * 100,
    participacion_acumulada = cumsum(participacion_total)
  )

View(resumen_bancos)

ggplot(datos_banco_dia, aes(y = volumen_usd / 1000000)) +
  geom_boxplot(fill = "steelblue") +
  labs(
    title = "Diagrama de caja del volumen diario",
    y = "Millones de USD"
  ) +
  theme_minimal()

Q1 <- quantile(datos_banco_dia$volumen_usd, 0.25)

Q3 <- quantile(datos_banco_dia$volumen_usd, 0.75)

RIC <- Q3 - Q1

limite_inferior <- Q1 - 1.5 * RIC

limite_superior <- Q3 + 1.5 * RIC

limite_inferior
limite_superior

atipicos_volumen <- datos_banco_dia %>%
  filter(
    volumen_usd < limite_inferior |
      volumen_usd > limite_superior
  ) %>%
  arrange(desc(volumen_usd))

View(atipicos_volumen)

nrow(atipicos_volumen)

nrow(atipicos_volumen) /
  nrow(datos_banco_dia) * 100

datos_banco_dia <- datos_banco_dia %>%
  mutate(
    log_volumen = log1p(volumen_usd)
  )

ggplot(datos_banco_dia, aes(x = log_volumen)) +
  geom_histogram(
    bins = 40,
    fill = "seagreen",
    color = "white"
  ) +
  labs(
    title = "Distribución del volumen transformado",
    subtitle = "Transformación logarítmica",
    x = "ln(1 + Volumen USD)",
    y = "Frecuencia"
  ) +
  theme_minimal()

# Transformacion logaritmica de variables

datos_banco_dia <- datos_banco_dia %>%
  mutate(
    log_transacciones = log1p(transacciones),
    log_monto_promedio = log1p(monto_promedio),
    log_cotizaciones = log1p(cotizaciones)
  )

distribuciones <- datos_banco_dia %>%
  select(
    volumen_usd,
    log_volumen,
    transacciones,
    log_transacciones,
    monto_promedio,
    log_monto_promedio,
    cotizaciones,
    log_cotizaciones
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variable",
    values_to = "valor"
  )

ggplot(distribuciones, aes(x = valor)) +
  geom_histogram(
    bins = 30,
    fill = "steelblue",
    color = "white"
  ) +
  facet_wrap(
    ~ variable,
    scales = "free",
    ncol = 2
  ) +
  labs(
    title = "Distribucion de las variables",
    subtitle = "Variables originales y transformadas",
    x = "Valor",
    y = "Frecuencia"
  ) +
  theme_minimal()
variables_pca <- datos_banco_dia %>%
  select(
    log_volumen,
    log_transacciones,
    log_monto_promedio,
    log_cotizaciones,
    tc_rango,
    tc_desviacion,
    diferencial_pct,
    participacion
  )

matriz_correlacion <- cor(variables_pca)

round(matriz_correlacion, 2)

corrplot(
  matriz_correlacion,
  method = "color",
  type = "upper",
  addCoef.col = "black",
  tl.col = "black",
  tl.srt = 45,
  tl.cex = 0.7,
  number.cex = 0.7,
  diag = FALSE,
  mar = c(0, 0, 2, 0)
)

# Guardar base para el modelado

write_csv(
  datos_banco_dia,
  "datos/procesados/datos_modelado.csv"
)
