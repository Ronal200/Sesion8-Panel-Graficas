# Wallet UNSAAC: Sesión 8, panel y gráficas

**Curso:** Desarrollo de Software II (IF616BIN), UNSAAC, 2026-II
**Docente:** Mtro. Ing. Yover Collantes Valer
**Alumno:** Ronal Franklin Choquenaira Garcia
**Rama:** `sesion-08`


## 1. Qué se construyó

- Pestaña **Panel** entre Billetera y Perfil.
- Indicadores de ingresos, egresos y saldo.
- Gráfico circular por categoría y gráfico de barras por mes (`fl_chart`).
- Filtros por tipo y rango de fechas.
- Estados de carga, error y vacío.

## 2. Ejecución

```bash
flutter pub get
flutter run
```

## 3. Cálculo y filtros

`DashboardCalculator` está en el dominio y no depende de widgets ni de Firestore.
Primero filtra por tipo y fechas, luego suma, agrupa por categoría y por mes, y
ordena. Así los indicadores y las gráficas muestran los mismos datos.

El panel usa el mismo `MovementsBloc` de la billetera.

## 4. Decisiones de diseño

- Gráfico circular para ver las partes de un todo, con leyenda y montos.
- El porcentaje se muestra en el sector solo si es de al menos 8 %.
- Barras para comparar ingresos y egresos por mes, con eje desde cero.
- Margen superior del 25 % en el gráfico de barras.

## 5. Evidencias

### Preparación
![Analyze inicial](evidencias/C01.png)
![Pruebas iniciales: 157](evidencias/C02.png)
![Dependencia fl_chart](evidencias/C03.png)

### Panel y filtros
| Indicadores | Gráficas | Egresos |
|---|---|---|
| ![](evidencias/C05.jpg) | ![](evidencias/C06.jpg) | ![](evidencias/C07.jpg) |

| Ingresos | Selector de fechas | Rango aplicado |
|---|---|---|
| ![](evidencias/C08.jpg) | ![](evidencias/C09.jpg) | ![](evidencias/C10.jpg) |

### Estado vacío
<img src="evidencias/C11.jpg" width="300">

## 6. Pruebas

![Pruebas de la calculadora](evidencias/C04.png)
![Pruebas del panel](evidencias/C12.png)
![Analyze](evidencias/C13.png)
![Suite completa](evidencias/C14.png)

| Verificación | Resultado |
|---|---|
| Pruebas de la calculadora | 6 aprobadas |
| Pruebas del panel | 2 aprobadas |
| Suite completa antes de los retos | 165 aprobadas (antes 157) |
| `flutter analyze` antes de los retos | Sin observaciones |

## 7. Rendimiento

Se midió en modo profile con DevTools. En el tramo capturado el promedio fue de
115 FPS y los cuadros estuvieron por debajo de 16 ms. Hubo un cuadro marcado
como lento para la pantalla de 120 Hz. No se agregó caché ni isolates.

![Rendimiento](evidencias/C15.png)

## 8. Retos de ampliación

1. **Saldo acumulado:** gráfica de líneas por día, con estado vacío. Respeta los filtros.
2. **Comparación mensual:** variación de egresos del mes actual frente al anterior.
   Si el anterior es cero, muestra "Sin base". No depende de los filtros.
3. **Exportar CSV:** copia categoría y total al portapapeles. No exporta
   identificadores, correos, títulos ni fechas de movimientos.

| Saldo acumulado | Serie vacía | Comparación |
|---|---|---|
| ![](evidencias/R02.jpg) | ![](evidencias/R03.jpg) | ![](evidencias/R04.jpg) |

| CSV copiado | Contenido del CSV |
|---|---|
| ![](evidencias/R05.jpg) | ![](evidencias/R06.jpg) |

### Verificación de los retos
![Pruebas de los retos](evidencias/R01.png)
![Analyze](evidencias/R07.png)
![Suite completa](evidencias/R08.png)

## 9. Control de versiones

![Commit del panel](evidencias/C16.png)
![Commit de los retos](evidencias/R09.png)

## 10. E3: problema, brechas y plan

**Problema y usuario:** [completar]
**ODS:** [completar]

| Brecha | Plan de cierre |
|---|---|
| En tema oscuro, ingresos y egresos tienen colores casi iguales | Usar colores contrastados |
| Las etiquetas superiores del eje Y se superponen en las barras | Ocultar la etiqueta del máximo |
| El selector de fechas aparece en inglés | Configurar la localización en español |
| Falta evidencia visual del estado de error | Simular un fallo del repositorio |

## 11. Declaración de uso de IA

Utilicé Claude para transcribir el código de la guía, completar los widgets que
la guía no mostraba, desarrollar los tres retos y redactar este README. Revisé
y ejecuté el código en mi proyecto.
