# PROYECTO FINAL - MINERIA DE DATOS
# 05. Analisis de componentes principales

library(tidyverse)

datos_modelado <- read_csv(
  "datos/procesados/datos_modelado.csv"
)
variables_pca <- datos_modelado %>%
  select(
    log_volumen,
    log_transacciones,
    log_cotizaciones,
    tc_desviacion,
    diferencial_pct,
    participacion
  )

View(variables_pca)

dim(variables_pca)

colSums(is.na(variables_pca))

# Estandarizacion de las variables

datos_estandarizados <- scale(variables_pca)

View(datos_estandarizados)

round(colMeans(datos_estandarizados), 6)

apply(datos_estandarizados, 2, sd)

# Analisis de componentes principales

modelo_pca <- prcomp(
  datos_estandarizados,
  center = FALSE,
  scale. = FALSE
)

summary(modelo_pca)

autovalores <- modelo_pca$sdev^2

autovalores

autovectores <- modelo_pca$rotation

round(autovectores, 4)

varianza_explicada <- autovalores /
  sum(autovalores) * 100

round(varianza_explicada, 2)

round(cumsum(varianza_explicada), 2)


summary(modelo_pca)

autovalores

round(autovectores, 4)

round(cumsum(varianza_explicada), 2)

# Tabla de resultados del PCA

resultados_pca <- data.frame(
  componente = paste0("PC", 1:6),
  autovalor = autovalores,
  varianza = varianza_explicada,
  acumulada = cumsum(varianza_explicada)
)

View(resultados_pca)

ggplot(resultados_pca,
       aes(x = componente, y = autovalor, group = 1)) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(color = "steelblue", size = 3) +
  geom_hline(
    yintercept = 1,
    linetype = "dashed",
    color = "red"
  ) +
  labs(
    title = "Grafico de sedimentacion",
    subtitle = "Criterio de Kaiser",
    x = "Componente principal",
    y = "Autovalor"
  ) +
  theme_minimal()

ggplot(resultados_pca,
       aes(x = componente, y = acumulada, group = 1)) +
  geom_line(color = "seagreen", linewidth = 1) +
  geom_point(color = "seagreen", size = 3) +
  geom_hline(
    yintercept = 80,
    color = "red",
    linetype = "dashed"
  ) +
  geom_text(
    aes(label = paste0(round(acumulada, 2), "%")),
    vjust = -1,
    size = 3.5
  ) +
  scale_y_continuous(limits = c(0, 110)) +
  labs(
    title = "Varianza acumulada",
    x = "Componente principal",
    y = "Porcentaje acumulado"
  ) +
  theme_minimal()

round(modelo_pca$rotation, 4)

cargas_pca <- cor(
  datos_estandarizados,
  modelo_pca$x
)

round(cargas_pca, 4)


