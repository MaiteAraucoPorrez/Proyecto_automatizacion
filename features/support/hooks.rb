require 'fileutils'

# BeforeAll / AfterAll (no vistos en clase): una vez por ejecucion
BeforeAll do
  FileUtils.mkdir_p('reports/screenshots')
  FileUtils.rm_f(Dir.glob('reports/screenshots/*.{png,html}'))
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

# Con etiqueta (visto en clase): los features con @maximize abren Chrome maximizado
Before('@maximize') do
  Capybara.current_session.driver.browser.manage.window.maximize unless ENV['HEADLESS'] == 'true'
end

# Before / After por escenario (vistos en clase)
Before do |scenario|
  @scenario_started_at = Time.now
  @last_step_at        = nil
  @step_number         = 0
  @scenario_slug       = scenario.name.gsub(/[^\w]+/, '_')[0, 50]

  # Una carpeta de capturas por feature; los @bug van aparte (<feature>_bug)
  @feature_dir = File.basename(scenario.location.file, '.feature')
  @feature_dir += '_bug' if scenario.source_tag_names.include?('@bug')
  @screenshots_dir = File.expand_path(File.join('reports', 'screenshots', @feature_dir))
  unless $cleaned_feature_dirs.include?(@feature_dir)
    FileUtils.rm_rf(@screenshots_dir)
    $cleaned_feature_dirs << @feature_dir
  end
  FileUtils.mkdir_p(@screenshots_dir)
end

# After corre siempre: captura por escenario, resumen en consola y cierre del navegador
# (Chrome arranca limpio en cada escenario para que el carrito no se arrastre)
After do |scenario|
  estado = scenario.status.to_s.upcase
  $scenario_count   += 1
  $scenario_results[estado] += 1

  begin
    $feature_scenario_count[@feature_dir] += 1
    nombre = format('%03d_%s_%s_%s.png', $feature_scenario_count[@feature_dir], @scenario_slug, estado, Time.now.strftime('%H%M%S'))
    # Ruta absoluta: con una relativa Capybara la une a Capybara.save_path
    ruta   = File.join(@screenshots_dir, nombre)
    page.save_screenshot(ruta)
    attach(ruta, 'image/png')
  rescue StandardError => e
    warn "No se pudo guardar la captura: #{e.message}"
  end

  puts "   [#{estado}] #{scenario.name} - #{(Time.now - @scenario_started_at).round(1)} s"

  Capybara.current_session.driver.quit
  # Reusar 'options' duplica las barras de la ruta de chrome.exe en Windows: se crea un driver nuevo
  Capybara.send(:session_pool).clear
end

# Aviso de pasos lentos: avisa en consola cualquier paso que tarde mas de 5 s (sirve para encontrar esperas innecesarias)
# Mide el tiempo entre el fin de un paso y el fin del siguiente
AfterStep do |*args|
  ahora   = Time.now
  inicio  = @last_step_at || @scenario_started_at
  duracion = ahora - inicio
  @last_step_at = ahora
  next if duracion < 5

  step = args.last
  puts "   [LENTO] #{duracion.round(1)} s - #{step.respond_to?(:text) ? step.text : 'paso'}"
end

# Por paso (visto en clase): con EVIDENCE=true guarda una captura despues de cada paso
AfterStep do
  @step_number += 1
  next unless ENV['EVIDENCE'] == 'true'

  begin
    page.save_screenshot(File.expand_path("reports/evidence/#{@scenario_slug}_paso#{format('%02d', @step_number)}.png"))
  rescue StandardError => e
    warn "No se pudo guardar la evidencia: #{e.message}"
  end
end

# Video opcional (VIDEO=true, perfil -p video): un .mp4 por escenario grabado con ffmpeg.
# Carpeta de salida: VIDEO_DIR (por defecto ../evidencias_bugs_video)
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
    sleep 1.5
  rescue StandardError => e
    @io = nil
    warn "No se pudo iniciar la grabacion (instala ffmpeg: winget install Gyan.FFmpeg): #{e.message}"
  end

  # ffmpeg cierra bien el .mp4 cuando recibe la letra q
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

# Se define al final para correr despues de maximizar Chrome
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

# Los After corren en orden inverso: este se ejecuta antes de cerrar el navegador
After do
  next unless VideoRecorder.enabled?

  sleep 2
  VideoRecorder.stop
end

# Muestra el paso actual en la pagina para el video
AfterStep do |*args|
  next unless VideoRecorder.enabled?

  step = args.last
  text = step.respond_to?(:text) ? step.text : ''
  begin
    page.execute_script(STEP_BANNER_JS, "#{@video_label}  >>  #{text}")
  rescue StandardError
    nil
  end
  sleep 0.8
end
