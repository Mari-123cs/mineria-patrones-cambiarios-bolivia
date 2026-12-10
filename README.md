# Observatorio de Patrones Cambiarios de Bolivia

## Proyecto final - Minería de Datos I

**Autora:** Mariana Canaviri  
**Gestión:** 2026  
**Lenguaje de programación:** R  
**Fuente de información:** Banco Central de Bolivia (BCB)  
**Periodo:** 26 de junio al 8 de diciembre de 2026

---

## 1. Descripción del proyecto

El presente proyecto tiene como finalidad identificar y caracterizar patrones de comportamiento cambiario de las entidades bancarias de Bolivia mediante técnicas de minería de datos y aprendizaje no supervisado.

Se emplearon microdatos del Tipo de Cambio Oficial publicados por el Banco Central de Bolivia, aplicando técnicas de preparación, transformación, análisis exploratorio, reducción de dimensionalidad y agrupamiento.

## 2. Objetivo general

Identificar y caracterizar patrones de comportamiento cambiario de las entidades bancarias de Bolivia mediante el análisis de componentes principales (PCA) y métodos de clustering.

## 3. Características de los datos

| Indicador | Resultado |
|---|---:|
| Registros originales | 8.270 |
| Variables originales | 33 |
| Entidades bancarias | 14 |
| Fechas de corte | 114 |
| Observaciones banco-día | 1.562 |
| Transacciones | 223.757 |
| Volumen acumulado conocido | USD 4.341,03 millones |

## 4. Metodología

El proyecto se desarrolló siguiendo la metodología CRISP-DM:

1. Comprensión del negocio.
2. Comprensión de los datos.
3. Preparación de los datos.
4. Modelado.
5. Evaluación.
6. Despliegue.

### Técnicas aplicadas

- Limpieza y tratamiento de datos faltantes.
- Transformación de formato ancho a largo.
- Conciliación de datos.
- Análisis exploratorio de datos.
- Identificación de valores atípicos mediante RIC.
- Transformación logarítmica.
- Estandarización Z-score.
- Matriz de correlaciones.
- Análisis de componentes principales (PCA).
- K-means.
- K-medoids (PAM).
- Agrupamiento jerárquico mediante Ward.
- Método del codo.
- Coeficiente de Silhouette.
- Índice de Rand Ajustado (ARI).

## 5. Principales resultados

### Reducción de dimensionalidad

Se redujeron seis variables a tres componentes principales, conservando el 86,17% de la varianza total.

| Componente | Interpretación | Varianza explicada |
|---|---|---:|
| PC1 | Intensidad operativa | 61,43% |
| PC2 | Posicionamiento cambiario | 13,54% |
| PC3 | Dispersión cambiaria | 11,20% |

### Perfiles cambiarios identificados

| Indicador | Baja intensidad | Alta intensidad |
|---|---:|---:|
| Observaciones | 708 | 854 |
| Participación en la muestra | 45,33% | 54,67% |
| Volumen medio diario (USD) | 137.217 | 4.969.418 |
| Transacciones medias | 19,7 | 246 |
| Cotizaciones medias | 1,94 | 13,8 |
| Diferencial respecto al TCO | -2,63% | 0,103% |

### Validación de los modelos

| Método | Silhouette |
|---|---:|
| K-means | 0,4370 |
| K-medoids | 0,4403 |
| Jerárquico Ward | 0,4280 |

El índice de Rand Ajustado entre K-means con PCA y sin PCA fue de 0,9949, mostrando una concordancia casi perfecta entre ambos agrupamientos dentro de la muestra analizada.

## 6. Dashboard interactivo

El observatorio está compuesto por cinco secciones:

- Panorama general.
- Entidades bancarias.
- Componentes principales.
- Perfiles cambiarios.
- Validación metodológica.

Incluye gráficos interactivos, tablas dinámicas y filtros por entidad bancaria y rango de fechas.

**Acceso al dashboard interactivo:**

[Observatorio de Patrones Cambiarios de Bolivia](https://mari-123cs.github.io/mineria-patrones-cambiarios-bolivia/)

El dashboard se encuentra publicado mediante GitHub Pages y puede ser consultado desde cualquier navegador, sin necesidad de instalar R o RStudio.

## 7. Informe académico

[Consultar informe académico en PDF](informe.pdf)

El documento presenta la metodología, los resultados estadísticos, la interpretación económica, las conclusiones y las limitaciones de la investigación.

## 8. Estructura del repositorio

```
Proyecto_Mineria_TCO/
├── datos/
│   ├── originales/
│   └── procesados/
├── scripts/
│   ├── 01_importacion.R
│   ├── 02_limpieza.R
│   ├── 03_transformacion.R
│   ├── 04_exploracion.R
│   ├── 05_pca.R
│   └── 06_clustering.R
├── dashboard.Rmd
├── estilos.css
├── index.html
├── informe.qmd
├── informe.pdf
├── referencias.bib
├── Proyecto_Mineria_TCO.Rproj
└── README.md
```

## 9. Reproducibilidad

Para reproducir el análisis:

1. Descargar o clonar el repositorio.
2. Abrir el archivo Proyecto_Mineria_TCO.Rproj en RStudio.
3. Instalar las librerías necesarias.
4. Ejecutar los scripts en orden numérico.
5. Generar el dashboard mediante Knit.
6. Generar el informe académico mediante Quarto.

### Principales herramientas utilizadas

- R y RStudio.
- tidyverse.
- ggplot2.
- corrplot.
- cluster.
- mclust.
- flexdashboard.
- plotly.
- DT.
- crosstalk.
- Quarto.
- TinyTeX.
- GitHub y GitHub Pages.

## 10. Limitaciones

Los resultados corresponden al periodo analizado y a las operaciones reportadas por el BCB. La investigación tiene un alcance exploratorio y descriptivo, por lo que no permite establecer relaciones causales.


## 11. Fuente de información

Banco Central de Bolivia:

https://www.bcb.gob.bo/

---

Proyecto desarrollado con fines académicos.
