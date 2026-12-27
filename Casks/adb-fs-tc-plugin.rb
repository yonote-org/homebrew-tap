cask "adb-fs-tc-plugin" do
  arch arm: "arm64", intel: "x86_64"

  version "1.1.0"
  sha256 arm:   "6fcef0cf25332df48f030a0c39b73ff8b34f5f4596d53029168a4483e1389486",
         intel: "c3ac5267e1cc337926cb993d56e34e875166c5fe6aa1523bd46adca04c9d3667"

  url "https://github.com/yonote-org/adb-fs-tc-plugin/releases/download/v#{version}/adb-fs-tc-plugin-#{version}-macos-#{arch}.zip"
  name "ADB Filesystem DoubleCommander plugin"
  desc "ADB filesystem (WFX) plugin for Double Commander"
  homepage "https://github.com/yonote-org/adb-fs-tc-plugin"

  livecheck do
    url "https://github.com/yonote-org/adb-fs-tc-plugin"
    strategy :github_latest
  end

  artifact "adb-fs-tc-plugin.wfx",
           target: "#{HOMEBREW_PREFIX}/share/adb-fs-tc-plugin/adb-fs-tc-plugin.wfx"
  artifact "LICENCE",
           target: "#{HOMEBREW_PREFIX}/share/adb-fs-tc-plugin/LICENCE"

  # Registers the plugin in Double Commander's config on every install/upgrade;
  # re-runnable with `brew reinstall --cask`. Homebrew runs these steps in its
  # cask sandbox: the home directory is unreadable except for the paths
  # declared writable below, $HOME points at a scratch directory (so the
  # script looks the real home up in the passwd database), and Apple Events
  # are blocked, so DC cannot be asked to quit via AppleScript.
  # DC saves its config on quit, so it has to be closed for this. During an
  # upgrade Homebrew has already quit it by now (see `uninstall quit:` below)
  # and reopens it afterwards. Otherwise it is closed here with a SIGTERM,
  # which DC handles like closing its main window (uOSForms.pas installs a
  # SIGTERM handler that calls frmMain.Close): unsaved editors or running file
  # operations keep it open, in which case the edit is skipped with
  # instructions. It can't be reopened from here, as the sandbox doesn't allow
  # launching applications.
  postflight_steps do
    # Homebrew quarantines cask artifacts by default, and the plugin is only
    # ad-hoc signed - Gatekeeper would block Double Commander's dlopen of a
    # quarantined .wfx ("blocked to protect your Mac"). It is our own
    # artifact: strip the attribute. -d fails harmlessly when it is already
    # absent (e.g. installs with --no-quarantine).
    run "/usr/bin/xattr",
        args:         ["-d", "com.apple.quarantine",
                       "{{HOMEBREW_PREFIX}}/share/adb-fs-tc-plugin/adb-fs-tc-plugin.wfx"],
        must_succeed: false,
        print_stderr: false
    run "/bin/sh",
        writable_paths: ["Library/Preferences/doublecmd"],
        writable_base:  :home,
        print_stdout:   true,
        args:           ["-c", <<~'SH', "adb-fs-tc-plugin",
          wfx=$1
          eval "home=~$(id -un)"
          config="$home/Library/Preferences/doublecmd/doublecmd.xml"
          if [ ! -f "$config" ]; then
            echo "Double Commander has no config yet. Start it once, quit it, then run:"
            echo "  brew reinstall --cask adb-fs-tc-plugin"
            exit 0
          fi
          if grep -qF "<Path>$wfx</Path>" "$config"; then
            echo "Plugin already registered in Double Commander."
            exit 0
          fi
          was_running=false
          if /usr/bin/pgrep -qx doublecmd; then
            was_running=true
            echo "Closing Double Commander to update its plugin registration..."
            /usr/bin/pkill -x doublecmd
            i=0
            while [ $i -lt 30 ] && /usr/bin/pgrep -qx doublecmd; do
              sleep 0.5
              i=$((i + 1))
            done
          fi
          if /usr/bin/pgrep -qx doublecmd; then
            echo "Double Commander did not close - registration was skipped."
            echo "Quit it, then run: brew reinstall --cask adb-fs-tc-plugin"
            exit 0
          fi
          cp "$config" "$config.bak"
          # An older registration (this cask's previous names included) is
          # repointed in place, keeping its name and enabled state; otherwise
          # a new entry goes into <WfxPlugins>, expanding an empty element.
          if awk -v wfx="$wfx" '
            function entry() {
              print "      <WfxPlugin Enabled=\"True\">"
              print "        <Name>Android</Name>"
              print "        <Path>" wfx "</Path>"
              print "      </WfxPlugin>"
            }
            /<Path>[^<]*(adbfsplugin|adb-fs-tc-plugin)\.wfx<\/Path>/ && !done {
              sub(/<Path>[^<]*<\/Path>/, "<Path>" wfx "</Path>")
              done = 1
            }
            /<WfxPlugins\/>/ && !done {
              print "    <WfxPlugins>"
              entry()
              print "    </WfxPlugins>"
              done = 1
              next
            }
            /<\/WfxPlugins>/ && !done {
              entry()
              done = 1
            }
            { print }
            END { exit !done }
          ' "$config.bak" > "$config.tmp"; then
            mv "$config.tmp" "$config"
            echo "Registered the plugin in Double Commander (backup: doublecmd.xml.bak)."
          else
            rm -f "$config.tmp"
            echo "Could not update $config - register the plugin manually (see caveats)."
          fi
          if $was_running; then
            echo "Double Commander was closed for this - open it again."
          fi
          echo "The plugin is the Android entry in the drive list."
        SH
                         "{{HOMEBREW_PREFIX}}/share/adb-fs-tc-plugin/adb-fs-tc-plugin.wfx"]
  end

  # Deregisters the plugin from Double Commander's config on uninstall, closing
  # Double Commander like the postflight if Homebrew could not quit it.
  uninstall_postflight_steps do
    run "/bin/sh",
        writable_paths: ["Library/Preferences/doublecmd"],
        writable_base:  :home,
        print_stdout:   true,
        args:           ["-c", <<~'SH', "adb-fs-tc-plugin",
          wfx=$1
          eval "home=~$(id -un)"
          config="$home/Library/Preferences/doublecmd/doublecmd.xml"
          if [ ! -f "$config" ] || ! grep -qF "<Path>$wfx</Path>" "$config"; then
            exit 0
          fi
          was_running=false
          if /usr/bin/pgrep -qx doublecmd; then
            was_running=true
            echo "Closing Double Commander to remove its plugin registration..."
            /usr/bin/pkill -x doublecmd
            i=0
            while [ $i -lt 30 ] && /usr/bin/pgrep -qx doublecmd; do
              sleep 0.5
              i=$((i + 1))
            done
          fi
          if /usr/bin/pgrep -qx doublecmd; then
            echo "Double Commander did not close - its plugin registration was left in place."
            echo "Remove it via Configuration -> Options... -> Plugins -> File System Plugins (WFX)."
            exit 0
          fi
          cp "$config" "$config.bak"
          # Drops the <WfxPlugin> element whose <Path> is this install.
          awk -v wfx="$wfx" '
            /<WfxPlugin[ >]/ { block = $0; in_block = 1; next }
            in_block {
              block = block "\n" $0
              if ($0 ~ /<\/WfxPlugin>/) {
                if (index(block, "<Path>" wfx "</Path>") == 0) print block
                in_block = 0
              }
              next
            }
            { print }
          ' "$config.bak" > "$config.tmp" && mv "$config.tmp" "$config"
          echo "Removed the plugin registration from Double Commander (backup: doublecmd.xml.bak)."
          if $was_running; then
            echo "Double Commander was closed for this - open it again."
          fi
        SH
                         "{{HOMEBREW_PREFIX}}/share/adb-fs-tc-plugin/adb-fs-tc-plugin.wfx"]
  end

  # Homebrew reopens it after an upgrade.
  uninstall quit: "com.company.doublecmd"

  caveats <<~EOS
    The plugin registers itself in Double Commander automatically, as the
    Android entry in the drive list (Alt+F1 / Alt+F2). If Double Commander is
    running it is closed first (as if its main window were closed - unsaved
    editors or running operations keep it open). It is reopened after an
    upgrade; otherwise open it again yourself. If registration was skipped,
    quit Double Commander and run:
      brew reinstall --cask adb-fs-tc-plugin
    Manual alternative in Double Commander:
      Configuration -> Options... -> Plugins -> File System Plugins (WFX)
      -> Add -> #{HOMEBREW_PREFIX}/share/adb-fs-tc-plugin/adb-fs-tc-plugin.wfx
  EOS
end
