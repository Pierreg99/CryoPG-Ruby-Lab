# Portable installers / Plattforminstaller
User-local installation for Windows, Linux and macOS. Packages include the Ruby software source and installers, not a bundled Ruby/Tk runtime. Ruby >=3.3, csv gem, and optionally Bundler/SQLite/Tk must already be installed. No administrator access needed. No MSI/DEB/PKG signatures or system registration. Installer refuses existing destinations and never touches ~/.cryo-ruby or CRYO_DATA_DIR.

After extracting the matching CI archive:
- Windows: `powershell -File packaging/install-windows.ps1 -Prefix C:\Users\you\RubySuiteV3`
- Linux: `sh packaging/install-linux.sh "$HOME/.local/share/cryopg-ruby-suite-v3"`
- macOS: `sh packaging/install-macos.sh "$HOME/Library/Application Support/CryoPG/RubySuiteV3"`

From the installed directory, `ruby exe/cryo-software help`; for optional dependencies `bundle install`. Launch individual GUI: `bundle exec ruby apps/software-desktop/main.rb --tool color`. Native desktop requires wish. Web Studio: `bundle exec rackup apps/software-studio/config.ru -o 127.0.0.1 -p 9393`. Navigate to /tool/color?action=hex or choose dashboard cards.

DE: Installer kopiert die Programme in ein neues Benutzerverzeichnis, ohne Systemänderungen oder Datenmigration. Vorhandenes Ziel wird nicht überschrieben. Upgrade in neues Verzeichnis; alte Installation kann nach eigener Datensicherung entfernt werden. Die CI erzeugt portable Archive mit SHA-256, keine signierten nativen Systempakete. Windows/macOS-GUI separat prüfen.

[Installer sources](../packaging) · [V3 manual](SOFTWARE-V3.md)
