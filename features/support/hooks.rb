require 'fileutils'

# ===========================================================================
# HOOKS (como en clase: se definen por nivel -> escenario, paso y etiqueta)
# ===========================================================================

# ---------------------------------------------------------------------------
# Hooks de EJECUCION completa (no vistos en clase): BeforeAll / AfterAll
# ---------------------------------------------------------------------------
BeforeAll do
  # Las capturas se guardan en una carpeta por feature (reports/screenshots/<feature>/).
  # La carpeta de un feature se limpia solo cuando ese feature se vuelve a ejecutar (ver el hook Before),
  # asi correr un feature no borra las capturas de los demas.
  FileUtils.mkdir_p('reports/screenshots')
  FileUtils.rm_f(Dir.glob('reports/screenshots/*.{png,html}'))   # capturas sueltas de versiones anteriores
  FileUtils.rm_rf('reports/screenshots/reports')                 # carpeta anidada de versiones anteriores
  $cleaned_feature_dirs = []
  $feature_scenario_count = Hash.new(0)
  FileUtils.mkdir_p('reports/evidence')
  FileUtils.rm_f(Dir.glob('reports/evidence/*.png')) if ENV['EVIDENCE'] == 'true'
  $suite_started_at = Time.now
  $scenario_count   = 0
  $scenario_results = Hash.new(0)
  puts "== Inicio de la ejecucion: #{$suite_started_at.strftime('%H:%M:%S')} =="
end

AfterAll do
  total = $scenario_results.values.sum
  resumen = $scenario_results.map { |estado, n| "#{estado}: #{n}" }.join(' | ')
  puts "== Fin de la ejecucion. #{total} escenarios (#{resumen}) en #{(Time.now - $suite_started_at).round(1)} s =="
  puts "== Capturas por escenario en reports/screenshots =="
end

# ---------------------------------------------------------------------------
# Hook con ETIQUETA (visto en clase: Before '@maximize')
# Los features que llevan @maximize abren Chrome maximizado.
# ---------------------------------------------------------------------------
Before('@maximize') do
  Capybara.current_session.driver.browser.manage.window.maximize unless ENV['HEADLESS'] == 'true'
end

# ---------------------------------------------------------------------------
# Hooks de ESCENARIO (Before / After, vistos en clase)
# ---------------------------------------------------------------------------
Before do |scenario|
  @scenario_started_at = Time.now
  @step_number         = 0
  @scenario_slug       = scenario.name.gsub(/[^\w]+/, '_')[0, 50]

  # Carpeta de capturas: una por feature; los escenarios @bug van aparte (<feature>_bug)
  # para que correr -p bug no borre las capturas del Smoke Test del mismo feature.
  @feature_dir = File.basename(scenario.location.file, '.feature')
  @feature_dir += '_bug' if scenario.source_tag_names.include?('@bug')
  @screenshots_dir = File.expand_path(File.join('reports', 'screenshots', @feature_dir))
  unless $cleaned_feature_dirs.include?(@feature_dir)
    FileUtils.rm_rf(@screenshots_dir)
    $cleaned_feature_dirs << @feature_dir
  end
  FileUtils.mkdir_p(@screenshots_dir)
end

# After corre SIEMPRE, aunque el escenario falle o se omita.
# 1) Captura de pantalla de CADA escenario (nombre + estado + hora) y la adjunta al reporte HTML.
# 2) Muestra el estado y el tiempo del escenario en consola.
# 3) Cierra el navegador (como en los ejemplos del docente). Chrome arranca limpio en cada escenario,
#    asi el carrito de SauceDemo (localStorage) no se arrastra entre escenarios.
After do |scenario|
  estado = scenario.status.to_s.upcase # PASSED / FAILED / SKIPPED ...
  $scenario_count   += 1
  $scenario_results[estado] += 1

  begin
    $feature_scenario_count[@feature_dir] += 1
    nombre = format('%03d_%s_%s_%s.png', $feature_scenario_count[@feature_dir], @scenario_slug, estado, Time.now.strftime('%H%M%S'))
    # Ruta absoluta: con una ruta relativa Capybara la une a Capybara.save_path y la captura
    # terminaba en reports/screenshots/reports/screenshots (y la limpieza del inicio no la encontraba).
    ruta   = File.join(@screenshots_dir, nombre)
    page.save_screenshot(ruta)
    attach(ruta, 'image/png') # aparece dentro del reporte HTML
  rescue StandardError => e
    warn "No se pudo guardar la captura: #{e.message}"
  end

  puts "   [#{estado}] #{scenario.name} - #{(Time.now - @scenario_started_at).round(1)} s"

  Capybara.current_session.driver.quit
  # Descarta la sesion para que el siguiente escenario cree un driver con 'options' nuevas.
  # (Reusar el mismo objeto 'options' hace que Selenium duplique las barras '\' de la ruta de
  # chrome.exe en cada relanzamiento en Windows, hasta que la ruta deja de ser valida.)
  Capybara.send(:session_pool).clear
end

# ---------------------------------------------------------------------------
# Hook de PASO (visto en clase: "step hooks"): AfterStep
# Con EVIDENCE=true guarda una captura despues de cada paso (evidencias para el board).
# Uso: bundle exec cucumber -p evidence
# ---------------------------------------------------------------------------
AfterStep do
  @step_number += 1
  next unless ENV['EVIDENCE'] == 'true'

  begin
    page.save_screenshot(File.expand_path("reports/evidence/#{@scenario_slug}_paso#{format('%02d', @step_number)}.png"))
  rescue StandardError => e
    warn "No se pudo guardar la evidencia: #{e.message}"
  end
end

# ===========================================================================
# VIDEO de la automatizacion (opcional, solo si VIDEO=true; perfil: -p video)
# Graba la pantalla con ffmpeg mientras corre cada escenario y muestra abajo, en el
# navegador, el paso que se esta ejecutando. Un video por escenario: BUG-013_01_nombre.mp4
# Requisitos (Windows): ffmpeg instalado (winget install Gyan.FFmpeg). Si falta, la corrida
# sigue normal y solo avisa que no se pudo grabar. Carpeta de salida: VIDEO_DIR
# (por defecto ../evidencias_bugs_video, es decir, junto a la carpeta del proyecto).
# ===========================================================================
module VideoRecorder
  def self.enabled?
    ENV['VIDEO'] == 'true'
  end

  def self.start(path)
    FileUtils.mkdir_p(File.dirname(path))
    cmd = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 'gdigrab', '-framerate', '15', '-i', 'desktop',
           '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2', '-c:v', 'libx264', '-preset', 'ultrafast',
           '-pix_fmt', 'yuv420p', path]
    @io = IO.popen(cmd, 'w')
    sleep 1.5 # deja que ffmpeg empiece a grabar antes del primer paso
  rescue StandardError => e
    @io = nil
    warn "No se pudo iniciar la grabacion (instala ffmpeg: winget install Gyan.FFmpeg): #{e.message}"
  end

  # ffmpeg termina limpio (y el .mp4 queda valido) cuando recibe la letra q
  def self.stop
    return unless @io

    begin
      @io.write('q')
      @io.flush
    rescue StandardError
      nil
    end
    begin
      @io.close
    rescue StandardError
      nil
    end
    @io = nil
  end
end

STEP_BANNER_JS = <<~JS.freeze
  var d = document.getElementById('__step_banner');
  if (!d) {
    d = document.createElement('div');
    d.id = '__step_banner';
    d.style.cssText = 'position:fixed;left:0;right:0;bottom:0;background:#111;color:#fff;padding:10px 14px;' +
                      'font:bold 15px monospace;z-index:2147483647;';
    document.body.appendChild(d);
  }
  d.textContent = arguments[0];
JS

# Se define al final: asi corre despues de maximizar Chrome y de preparar el escenario
Before do |scenario|
  next unless VideoRecorder.enabled?

  bug = scenario.source_tag_names.find { |t| t.match?(/\A@BUG-\d+\z/) }.to_s.delete('@')
  bug = 'SIN_BUG' if bug.empty?
  $video_seq ||= Hash.new(0)
  $video_seq[bug] += 1
  @video_label = "#{bug} | #{scenario.name}"
  dir = File.expand_path(ENV['VIDEO_DIR'] || '../evidencias_bugs_video')
  VideoRecorder.start(File.join(dir, format('%s_%02d_%s.mp4', bug, $video_seq[bug], @scenario_slug)))
end

# After corre en orden inverso: este se define despues del After principal, asi que se ejecuta ANTES
# de cerrar el navegador y la grabacion alcanza a mostrar el resultado final.
After do
  next unless VideoRecorder.enabled?

  sleep 2
  VideoRecorder.stop
end

# Con VIDEO=true: muestra el paso actual en la pagina y espera un momento para que se entienda en el video
AfterStep do |*args|
  next unless VideoRecorder.enabled?

  step = args.last
  text = step.respond_to?(:text) ? step.text : ''
  begin
    page.execute_script(STEP_BANNER_JS, "#{@video_label}  >>  #{text}")
  rescue StandardError
    nil # por ejemplo, si hay un alert abierto
  end
  sleep 0.8
end
