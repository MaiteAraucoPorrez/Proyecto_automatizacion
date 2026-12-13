# Automatización de Smoke Test - SauceDemo

![Estado](https://img.shields.io/badge/estado-completo-brightgreen)
![BDD](https://img.shields.io/badge/BDD-Cucumber-brightgreen)
![Ruby](https://img.shields.io/badge/Ruby-3.x-red)

Proyecto del **Automation Sprint** de la materia SIS-312 Gestión de Calidad de Sistemas (trabajo individual).

## Índice
1. [Descripción del proyecto](#descripción-del-proyecto)
2. [Estado del proyecto](#estado-del-proyecto)
3. [Funcionalidades automatizadas](#funcionalidades-automatizadas)
4. [Acceso al proyecto](#acceso-al-proyecto)
5. [Estructura de carpetas](#estructura-de-carpetas)
6. [Patrón Page Object Model](#patrón-page-object-model)
7. [Tecnologías utilizadas](#tecnologías-utilizadas)

## Descripción del proyecto
Framework de pruebas automatizadas con enfoque **BDD** para ejecutar un **Smoke Test** sobre la AUT
[SauceDemo](https://www.saucedemo.com/), una tienda en línea de ejemplo. Los escenarios se escriben en
Gherkin y se automatizan con Cucumber, Capybara y Selenium (Chrome), usando el patrón Page Object.

Los escenarios siguen **Given-When-Then** (con `And` para ampliar cada parte) y el estilo imperativo:
- **Given**: el contexto previo al comportamiento que se prueba (abrir el login, agregar un producto al carrito).
- **When**: la acción del usuario, paso a paso (escribir en un campo, hacer clic en un botón), con pasos genéricos reutilizables.
- **Then**: lo que el usuario ve y el estado completo en que queda (mensaje, pantalla actual, botones, contador del carrito), no solo un mensaje.

Cada escenario crea su contexto, ejecuta una sola cosa (un When-Then) y es independiente de los demás. El `Background`
de cada feature agrupa el login común en pasos explícitos (Given y And).

Todos los escenarios forman el **Smoke Test**: cubren el flujo crítico de compra del sitio. Cada feature lleva una
etiqueta de área (`@login`, `@carrito`, `@checkout`, `@logout`, `@catalogo`) y los defectos conocidos van con `@bug` y su id (`@BUG-001` ... `@BUG-023`; BUG-020 es visual y no se automatiza).

## Estado del proyecto
Sprint del 24 de noviembre al 2 de diciembre. Smoke Test de **36 escenarios** y **30 escenarios `@bug`** que
documentan los defectos conocidos (23 bugs reportados, 22 automatizados).

| Feature | Smoke Test | `@bug` |
|---|---|---|
| Login (`1login`) | 7 | - |
| Carrito (`2cart`) | 10 | BUG-002, BUG-006 |
| Checkout (`3checkout`) | 11 | BUG-001, BUG-003, BUG-004, BUG-022 |
| Logout (`4logout`) | 2 | BUG-007 |
| Catálogo y ordenamiento (`5products`) | 6 | BUG-005, BUG-023 |
| Usuarios especiales (`6usuarios_especiales`) | - | BUG-008 a BUG-019 y BUG-021 (21 escenarios) |

## Criterios de selección del smoke
Un escenario entra al smoke si cumple como mínimo **criticidad para el negocio** y **repetitividad**; tedioso y consume tiempo lo refuerzan. Cada feature lleva su nivel como etiqueta (`@criticidad-alta`, `@criticidad-media`), por ejemplo `cucumber -t @criticidad-alta`.

| Área | Criticidad | Por qué |
|---|---|---|
| Checkout | Alta | Un total mal calculado afecta el cobro e ingresos |
| Login | Alta | Sin acceso no se puede vender; protege las cuentas |
| Carrito | Alta | El precio mostrado debe ser el que se cobra |
| Logout | Alta | Seguridad de la sesión |
| Catálogo | Media | Es la vitrina de la tienda; un error resta confianza pero no impide comprar |

## Funcionalidades automatizadas
**Login** (`1login.feature`): login exitoso, usuario bloqueado, credenciales inválidas (`Scenario Outline`) y acceso directo a la página de productos sin sesión.

**Carrito** (`2cart.feature`): agregar uno o varios productos, precio de cada producto (`Scenario Outline`), quitar productos y contador del carrito.

**Checkout** (`3checkout.feature`): compra completa, compra de dos productos con totales calculados desde `TestData` (`Scenario Outline`), campos obligatorios, cancelar y volver al inicio.

**Logout** (`4logout.feature`): cerrar sesión y acceso restringido a rutas privadas.

**Catálogo** (`5products.feature`): productos, precios y foto de cada producto, ordenamiento por nombre y precio (`Scenario Outline`) y detalle de un producto.

**Usuarios especiales** (`6usuarios_especiales.feature`): problem_user, error_user, visual_user y performance_glitch_user; todos son escenarios `@bug`.

## Acceso al proyecto
1. Clonar el repositorio.
2. Instalar Ruby 3+ y Google Chrome, y luego las dependencias: `bundle install`
3. Ejecutar las pruebas:

| Comando | Qué hace |
|---|---|
| `bundle exec cucumber` | Todo el Smoke Test (excluye `@bug`) |
| `bundle exec cucumber -p bug` | Solo los bugs conocidos (fallan a propósito mientras el bug exista) |
| `bundle exec cucumber -p bug -t @BUG-013` | Un bug en particular |
| `bundle exec cucumber features/1login.feature` | Un solo feature |
| `bundle exec cucumber -p smoke` | Smoke Test completo con reporte HTML |
| `bundle exec cucumber -t @login` | Solo un área (por etiqueta) |
| `bundle exec cucumber -p headless` | Sin abrir la ventana de Chrome |
| `bundle exec cucumber -p video -t @BUG-001` | Graba un video del bug (requiere ffmpeg) |
| `grabar_bugs.bat` | Graba un video por cada bug en `..\evidencias_bugs_video` |

4. Revisar los resultados en la consola o en el reporte HTML. Cada escenario guarda una captura de pantalla en
   `reports/screenshots/<feature>/` (nombre, estado y hora) y la adjunta al reporte. Cada feature tiene su carpeta
   (los escenarios `@bug` van en `<feature>_bug`) y solo se limpia cuando ese feature se vuelve a ejecutar.
   El perfil `smoke` genera el reporte en `reports/`
   (por ejemplo, `reports/smoke_report.html`). También se puede generar con:
   `bundle exec cucumber features --format html --out reports/reporte.html`

> Windows con idioma español: si aparece `invalid byte sequence in UTF-8`, ejecutar una vez
> `ruby patch_cucumber_windows.rb`.

## Estructura de carpetas
```
features/
├── 1login.feature            Escenarios en Gherkin
├── step_definitions/         Pasos genéricos y reutilizables
└── support/
    ├── env.rb                Configuración de Capybara y Chrome
    ├── hooks.rb              Hooks (Before, After, BeforeAll, AfterAll, AfterStep)
    ├── test_data.rb          Datos de prueba
    ├── world_pages.rb        Acceso a los Page Objects desde los pasos
    └── pages/                Page Objects (uno por pantalla + BasePage)
reports/                      Reportes y capturas generados (no se versionan)
grabar_bugs.bat               Graba un video por bug (VIDEO=true, requiere ffmpeg)
patch_*.rb                    Parches opcionales para Windows
cucumber.yml                  Perfiles de ejecución
Gemfile                       Dependencias
```

## Patrón Page Object Model
Cada pantalla de SauceDemo tiene una clase en `features/support/pages/` que **guarda sus selectores y expone
lo que el usuario puede hacer o ver en ella**. Los pasos (`step_definitions/`) nunca contienen selectores:
solo llaman a los Page Objects y hacen las verificaciones (`expect`).

| Clase | Pantalla |
|---|---|
| `BasePage` | Comportamiento común: carrito, menú lateral, pestañas y acciones por texto visible |
| `LoginPage` | Login |
| `InventoryPage` | Catálogo de productos y ordenamiento |
| `ProductDetailPage` | Detalle de un producto |
| `CartPage` | Carrito |
| `CheckoutPage` | Checkout (datos, resumen y confirmación) |
| `SauceLabsPage` | Sitio externo al que lleva "About" |

**Por qué se usa:**
- **Un cambio de interfaz se corrige en un solo archivo.** Si cambia el selector del botón de login, se edita
  `LoginPage` y los 65 escenarios siguen funcionando.
- **Los pasos se leen como el comportamiento del usuario** (`inventory_page.active_sort_option`), no como código
  del navegador.
- **Se reutiliza**: un método de página sirve para muchos escenarios.
- **Las verificaciones quedan en los pasos**: las páginas devuelven datos o `true/false` y no deciden si una
  prueba pasa o falla.

Los selectores usan CSS (clases y atributos `data-test`) y XPath donde se necesita ubicar por el texto
visible o recorrer del elemento al contenedor.

## Tecnologías utilizadas
Ruby, Cucumber, Gherkin, Capybara, Selenium WebDriver, RSpec y Chrome.
