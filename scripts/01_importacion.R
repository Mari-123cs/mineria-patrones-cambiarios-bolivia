dir.create("datos")
dir.create("datos/originales")
dir.create("datos/procesados")
dir.create("scripts")
dir.create("graficos")

getwd()
#file.copy(file.choose(), "datos/originales/")
list.files("datos/originales")

#install.packages("tidyverse")
library(tidyverse)

datos <- read_delim(
  "datos/originales/Microdatos_TCO_2026_06_26_al_2026_12_08.csv",
  delim = ";",
  skip = 8,
  col_names = FALSE,
  col_types = cols(.default = col_character()),
  trim_ws = TRUE
)

View(datos)

head(datos)

tail(datos)

dim(datos)

names(datos)

str(datos)

glimpse(datos)

summary(datos)

######Prepracion y limpieza de los datos####

#Primer problema: Recuperar los encabezados

encabezados <- readLines(
  "datos/originales/Microdatos_TCO_2026_06_26_al_2026_12_08.csv",
  n = 8
)

encabezados

