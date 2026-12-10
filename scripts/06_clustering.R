# PROYECTO FINAL - MINERIA DE DATOS
# 06. Clustering

library(tidyverse)
library(cluster)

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

datos_estandarizados <- scale(variables_pca)

modelo_pca <- prcomp(
  datos_estandarizados,
  center = FALSE,
  scale. = FALSE
)

scores_pca <- as.data.frame(modelo_pca$x[, 1:3])

datos_cluster <- datos_modelado %>%
  select(banco, fecha_corte) %>%
  bind_cols(scores_pca)

View(datos_cluster)
dim(datos_cluster)


set.seed(123)

wss <- numeric(8)

for (k in 1:8) {
  km <- kmeans(scores_pca, centers = k, nstart = 25)
  wss[k] <- km$tot.withinss
}

elbow_df <- data.frame(
  k = 1:8,
  wss = wss
)

View(elbow_df)


ggplot(elbow_df, aes(x = k, y = wss)) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(color = "steelblue", size = 3) +
  scale_x_continuous(breaks = 1:8) +
  labs(
    title = "Metodo del codo",
    x = "Numero de clusters",
    y = "Suma de cuadrados intra-cluster"
  ) +
  theme_minimal()

silhouette_prom <- numeric(7)

for (k in 2:8) {
  km <- kmeans(scores_pca, centers = k, nstart = 25)
  sil <- silhouette(km$cluster, dist(scores_pca))
  silhouette_prom[k - 1] <- mean(sil[, 3])
}

sil_df <- data.frame(
  k = 2:8,
  silhouette = silhouette_prom
)

View(sil_df)

ggplot(sil_df, aes(x = k, y = silhouette)) +
  geom_line(color = "seagreen", linewidth = 1) +
  geom_point(color = "seagreen", size = 3) +
  scale_x_continuous(breaks = 2:8) +
  labs(
    title = "Coeficiente de Silhouette promedio",
    x = "Numero de clusters",
    y = "Silhouette promedio"
  ) +
  theme_minimal()

# Modelo final K-means

set.seed(123)

modelo_kmeans <- kmeans(
  scores_pca,
  centers = 2,
  nstart = 50,
  iter.max = 100
)

modelo_kmeans

datos_cluster <- datos_cluster %>%
  mutate(
    cluster = factor(modelo_kmeans$cluster)
  )

View(datos_cluster)

tamano_clusters <- datos_cluster %>%
  count(cluster) %>%
  mutate(
    porcentaje = n / sum(n) * 100
  )

View(tamano_clusters)

modelo_kmeans$centers

ggplot(
  datos_cluster,
  aes(x = PC1, y = PC2, color = cluster)
) +
  geom_point(size = 2, alpha = 0.6) +
  labs(
    title = "Agrupamiento de patrones cambiarios",
    subtitle = "K-means con dos clusters",
    x = "PC1 - Intensidad operativa (61,43%)",
    y = "PC2 - Posicionamiento cambiario (13,54%)",
    color = "Cluster",
    caption = "Fuente: Elaboracion propia con datos del BCB"
  ) +
  theme_minimal()

sil_final <- silhouette(
  modelo_kmeans$cluster,
  dist(scores_pca)
)

mean(sil_final[, 3])

plot(
  sil_final,
  col = c("steelblue", "seagreen"),
  main = "Silhouette del modelo K-means"
)

modelo_kmeans$betweenss /
  modelo_kmeans$totss * 100


datos_resultados <- datos_modelado %>%
  left_join(
    datos_cluster,
    by = c("banco", "fecha_corte")
  )

View(datos_resultados)

perfil_clusters <- datos_resultados %>%
  group_by(cluster) %>%
  summarise(
    observaciones = n(),
    volumen_medio = mean(volumen_usd),
    volumen_mediano = median(volumen_usd),
    transacciones_medias = mean(transacciones),
    monto_medio = mean(monto_promedio),
    cotizaciones_medias = mean(cotizaciones),
    tc_medio = mean(tc_ponderado),
    dispersion_media = mean(tc_desviacion),
    diferencial_medio = mean(diferencial_pct),
    participacion_media = mean(participacion),
    .groups = "drop"
  )

View(perfil_clusters)


# Identificacion economica de los clusters

datos_resultados <- datos_resultados %>%
  mutate(
    perfil = case_when(
      cluster == "1" ~ "Baja intensidad",
      cluster == "2" ~ "Alta intensidad"
    )
  )

View(datos_resultados)
print(perfil_clusters, width = Inf)

# Distribucion de perfiles por banco

perfil_bancos <- datos_resultados %>%
  count(banco, perfil) %>%
  group_by(banco) %>%
  mutate(
    porcentaje = n / sum(n) * 100
  ) %>%
  ungroup()

View(perfil_bancos)

ggplot(
  perfil_bancos,
  aes(
    x = banco,
    y = porcentaje,
    fill = perfil
  )
) +
  geom_col() +
  coord_flip() +
  scale_fill_manual(
    values = c(
      "Baja intensidad" = "#FA8072",
      "Alta intensidad" = "#00AEB5"
    )
  ) +
  labs(
    title = "Perfiles cambiarios por entidad bancaria",
    subtitle = "Distribucion durante los dias activos",
    x = "Entidad bancaria",
    y = "Porcentaje de dias activos",
    fill = "Perfil cambiario",
    caption = "Fuente: Elaboracion propia con datos del BCB"
  ) +
  theme_minimal()

ggplot(
  datos_resultados,
  aes(
    x = fecha_corte,
    y = banco,
    fill = perfil
  )
) +
  geom_tile() +
  scale_fill_manual(
    values = c(
      "Baja intensidad" = "#FA8072",
      "Alta intensidad" = "#00AEB5"
    )
  ) +
  labs(
    title = "Evolucion temporal de los perfiles cambiarios",
    subtitle = "Junio - diciembre de 2026",
    x = "Fecha de corte",
    y = "Entidad bancaria",
    fill = "Perfil",
    caption = "Fuente: Elaboracion propia con datos del BCB"
  ) +
  theme_minimal()

# Modelo K-medoids

modelo_pam <- pam(
  scores_pca,
  k = 2,
  metric = "euclidean"
)

modelo_pam$medoids

modelo_pam$silinfo$avg.width


# Matriz de distancias euclidianas

distancias <- dist(scores_pca)

# Agrupamiento jerarquico

modelo_jerarquico <- hclust(
  distancias,
  method = "ward.D2"
)

grupos_jerarquico <- cutree(
  modelo_jerarquico,
  k = 2
)

plot(
  modelo_jerarquico,
  labels = FALSE,
  hang = -1,
  main = "Dendrograma - Metodo de Ward",
  xlab = "Observaciones banco-dia",
  sub = "",
  ylab = "Distancia de fusion"
)

rect.hclust(
  modelo_jerarquico,
  k = 2,
  border = c("red", "blue")
)

comparacion_modelos <- data.frame(
  metodo = c(
    "K-means",
    "K-medoids",
    "Jerarquico Ward"
  ),
  
  silhouette = c(
    mean(sil_final[, 3]),
    
    modelo_pam$silinfo$avg.width,
    
    mean(
      silhouette(
        grupos_jerarquico,
        distancias
      )[, 3]
    )
  )
)

View(comparacion_modelos)


# Comparacion K-means y K-medoids

table(
  modelo_kmeans$cluster,
  modelo_pam$clustering
)

# Comparacion K-means y Ward

table(
  modelo_kmeans$cluster,
  grupos_jerarquico
)

install.packages("mclust")

library(mclust)

ari_pam <- adjustedRandIndex(
  modelo_kmeans$cluster,
  modelo_pam$clustering
)

ari_ward <- adjustedRandIndex(
  modelo_kmeans$cluster,
  grupos_jerarquico
)

ari_pam
ari_ward

set.seed(123)

modelo_sin_pca <- kmeans(
  datos_estandarizados,
  centers = 2,
  nstart = 50,
  iter.max = 100
)

ari_reduccion <- adjustedRandIndex(
  modelo_kmeans$cluster,
  modelo_sin_pca$cluster
)

ari_reduccion


# Guardar resultados del modelado

write_csv(
  datos_resultados,
  "datos/procesados/resultados_clustering.csv"
)

write_csv(
  perfil_clusters,
  "datos/procesados/perfil_clusters.csv"
)

write_csv(
  perfil_bancos,
  "datos/procesados/perfil_bancos.csv"
)

write_csv(
  comparacion_modelos,
  "datos/procesados/comparacion_modelos.csv"
)

write_csv(
  elbow_df,
  "datos/procesados/metodo_codo.csv"
)

write_csv(
  sil_df,
  "datos/procesados/silhouette.csv"
)


resultados_pca <- data.frame(
  componente = paste0("PC", 1:6),
  autovalor = modelo_pca$sdev^2,
  varianza = modelo_pca$sdev^2 /
    sum(modelo_pca$sdev^2) * 100
)

resultados_pca$acumulada <-
  cumsum(resultados_pca$varianza)

write_csv(
  resultados_pca,
  "datos/procesados/resultados_pca.csv"
)

cargas_pca <- cor(
  datos_estandarizados,
  modelo_pca$x
)

write_csv(
  as.data.frame(cargas_pca) %>%
    rownames_to_column("variable"),
  "datos/procesados/cargas_pca.csv"
)


# Resultados de validacion mediante ARI

validacion_ari <- data.frame(
  comparacion = c(
    "K-means vs K-medoids",
    "K-means vs Ward",
    "K-means con PCA vs sin PCA"
  ),
  ari = c(
    ari_pam,
    ari_ward,
    ari_reduccion
  )
)

write_csv(
  validacion_ari,
  "datos/procesados/validacion_ari.csv"
)
