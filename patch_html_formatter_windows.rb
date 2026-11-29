# Corrige el reporte HTML en blanco en Windows.
# Causa probable: el formatter lee main.js en modo texto y se corta en un caracter de control
# (Ctrl+Z, 0x1A), dejando el JavaScript del reporte incompleto. Se lee en modo binario.
# Uso (una sola vez):  ruby patch_html_formatter_windows.rb
spec   = Gem::Specification.find_by_name('cucumber-html-formatter')
loader = File.join(spec.full_gem_path, 'lib', 'cucumber', 'html_formatter', 'assets_loader.rb')
abort "No se encontro #{loader}" unless File.exist?(loader)

main_js = File.join(spec.full_gem_path, 'assets', 'main.js')
if File.exist?(main_js)
  puts "main.js contiene Ctrl+Z (0x1A): #{File.binread(main_js).include?("\x1A")}"
end

src = File.binread(loader).force_encoding(Encoding::UTF_8)
if src.include?('BinRead')
  puts 'Ya estaba parcheado.'
  exit
end

helper = <<~RUBY
  module Cucumber
    module HTMLFormatter
      module BinRead
        def self.call(path, *)
          File.binread(path).force_encoding(Encoding::UTF_8)
        end
      end
    end
  end
RUBY

File.write("#{loader}.bak", src) unless File.exist?("#{loader}.bak")
patched = src.gsub('File.read(', 'Cucumber::HTMLFormatter::BinRead.call(')
abort 'No se encontro File.read en assets_loader.rb; no se modifico nada.' if patched == src
File.binwrite(loader, helper + "\n" + patched)
puts "Parche aplicado en #{loader}"
