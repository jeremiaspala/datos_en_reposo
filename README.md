# Archive-OldFiles.ps1

## Descripción

Script en PowerShell para identificar y archivar archivos antiguos en
sistemas Windows.

Permite:

-   Ejecutar en modo simulación (Test Mode)
-   Mover archivos realmente
-   Exportar resultados a CSV
-   Excluir directorios dinámicamente
-   Filtrar fechas inválidas (archivos con timestamp corrupto)
-   Obtener estadísticas de espacio potencial a liberar

------------------------------------------------------------------------

## Objetivo

Identificar archivos que:

-   Sean más antiguos que una cantidad determinada de años (por defecto
    5).
-   Sean más nuevos que 01/01/1990 (para evitar archivos con fechas
    corruptas como 1970 o 1980).

Opcionalmente moverlos a una carpeta de archivo.

------------------------------------------------------------------------

## Requisitos

-   Windows PowerShell 5.1 o PowerShell 7+
-   Permisos de lectura sobre las rutas a analizar
-   Permisos de escritura si se utiliza el modo Move

------------------------------------------------------------------------

## Uso básico

Ejecutar en modo simulación (por defecto):

``` powershell
.\Archive-OldFiles.ps1
```

------------------------------------------------------------------------

## Parámetros disponibles

### -TestMode

Ejecuta el script en modo simulación.

No mueve archivos.\
Muestra:

-   Cantidad de archivos candidatos
-   Espacio potencial a liberar
-   Top 20 archivos más antiguos
-   Archivos con fecha inválida

Ejemplo:

``` powershell
.\Archive-OldFiles.ps1 -TestMode
```

------------------------------------------------------------------------

### -MoveFiles

Ejecuta el movimiento real de archivos.

Ejemplo:

``` powershell
.\Archive-OldFiles.ps1 -MoveFiles
```

Se recomienda ejecutar previamente en modo Test.

------------------------------------------------------------------------

### -ExportCSV

Exporta dos archivos:

-   Archivos_Candidatos_YYYYMMDD_HHMMSS.csv
-   Archivos_Fechas_Invalidas_YYYYMMDD_HHMMSS.csv

Ejemplo:

``` powershell
.\Archive-OldFiles.ps1 -ExportCSV
```

Por defecto se generan en:

C:`\Temp`{=tex}

------------------------------------------------------------------------

## Exclusión de directorios

El script permite ignorar directorios mediante un archivo externo
llamado:

exclude.txt

Ejemplo de contenido:

C:`\Backups`{=tex} C:`\Sistemas`{=tex}`\Logs`{=tex}
D:`\VirtualMachines`{=tex}

Características:

-   No escanea esas rutas
-   Ignora también todo su contenido interno
-   No requiere modificar el código
-   Ideal para versionado en Git

------------------------------------------------------------------------

## Lógica de fechas

El script evalúa:

File.LastWriteTime

Y aplica dos filtros:

1.  Debe ser más antiguo que el límite configurado (por ejemplo, 5
    años).
2.  Debe ser más nuevo que 01/01/1990.

Esto evita incluir archivos con fechas erróneas causadas por:

-   BIOS mal configurada
-   Timestamps corruptos
-   Errores históricos de sistema

------------------------------------------------------------------------

## Ejemplo de salida (modo Test)

Modo: TEST (No se mueve nada)\
Fecha límite: 23/02/2021 17:54:24

Archivos candidatos: 1523\
Espacio potencial: 83.4 GB\
Archivos con fecha inválida: 17

Top 20 más antiguos:\
...

------------------------------------------------------------------------

## Optimización de rendimiento

El script está optimizado para:

-   Utilizar Get-ChildItem -File directamente
-   Minimizar recorridos innecesarios
-   Evitar ordenamientos completos cuando no son necesarios
-   Reducir uso excesivo de estructuras pesadas

Es apto para:

-   File servers grandes
-   Shares con alto volumen de archivos
-   Carpetas históricas de backups

------------------------------------------------------------------------

## Casos de uso

-   Limpieza de servidores de archivos
-   Preparación previa a migración a NAS o SAN
-   Identificación de datos fríos
-   Auditoría de retención de información
-   Proyectos de consolidación de almacenamiento

------------------------------------------------------------------------

## Recomendaciones

Antes de ejecutar en modo Move:

1.  Ejecutar siempre primero en modo Test.
2.  Exportar CSV.
3.  Validar manualmente los resultados.
4.  Realizar backup si es entorno crítico.

------------------------------------------------------------------------

## Licencia

Recomendado publicar bajo licencia MIT.
