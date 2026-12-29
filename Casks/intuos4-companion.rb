cask "intuos4-companion" do
  version "2.2.1"
  sha256 "e29681c17840cd6ce9aeb60e1f49937c81186b0ca13765b6442a7e9c714e8b8a"

  url "https://github.com/yonote-org/Intuos4Companion/releases/download/v#{version}/Intuos4Companion.zip"
  name "Intuos4 Companion"
  desc "OpenTabletDriver plugin for the Wacom Intuos4 Wireless tablet"
  homepage "https://github.com/yonote-org/Intuos4Companion"

  livecheck do
    url :url
    strategy :github_latest
  end

  # Same folder as when installed from the repository of OpenTabletDriver's Plugin Manager
  plugin_dir = "#{Dir.home}/Library/Application Support/OpenTabletDriver/Plugins/Intuos4 Companion"

  artifact "Intuos4Companion.dll", target: "#{plugin_dir}/Intuos4Companion.dll"
  artifact "metadata.json", target: "#{plugin_dir}/metadata.json"

  # Plugins are only loaded when OpenTabletDriver starts. Homebrew reopens it after an upgrade.
  uninstall quit:  "net.opentabletdriver",
            rmdir: plugin_dir

  zap :not_required

  caveats <<~EOS
    #{token} is a plugin and needs OpenTabletDriver 0.6.8.1 or later.

    Restart OpenTabletDriver, select "Intuos4 Companion" in the Tools tab,
    tick Enable, then click Save and Apply.

    When the plugin is upgraded, OpenTabletDriver is restarted if it is
    running. Settings that are not saved are lost.

    If you already installed the plugin in the Plugin Manager, uninstall that
    copy there first, or it will be loaded twice.
  EOS
end
