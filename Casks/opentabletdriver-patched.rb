cask "opentabletdriver-patched" do
  arch arm: "arm64", intel: "x64"

  version "0.6.8.1.2"
  sha256 arm:   "5230b20ae130cb1e4d85e909a7fb27489aa9801b118e7f1254679120a6fa496c",
         intel: "a433737f730c7dda17946056a6069d0f9ce4d79c2e943119222ac5d3ec295ad4"

  url "https://github.com/nyouna/OpenTabletDriver/releases/download/v#{version}/OpenTabletDriver-#{version}_osx-#{arch}.tar.gz"
  name "OpenTabletDriver (patched)"
  desc "Graphics tablet driver, unofficial build with extra keys and a Dock fix"
  homepage "https://github.com/nyouna/OpenTabletDriver/"

  livecheck do
    url :url
    strategy :github_latest
  end

  conflicts_with cask: "opentabletdriver"
  depends_on macos: :monterey

  app "OpenTabletDriver.app"

  uninstall quit: "net.opentabletdriver"

  zap trash: [
    "~/Library/Application Support/OpenTabletDriver",
    "~/Library/Caches/OpenTabletDriver",
    "~/Library/Preferences/net.opentabletdriver.plist",
    "~/Library/Saved Application State/net.opentabletdriver.savedState",
  ]

  caveats <<~EOS
    This is an unofficial build of OpenTabletDriver 0.6.8.1. It adds the
    F13 to F19 keys to bindings, and lets the pen reveal a hidden Dock:
      https://github.com/OpenTabletDriver/OpenTabletDriver/pull/5416
      https://github.com/OpenTabletDriver/OpenTabletDriver/pull/5418

    It is not notarized by Apple, so macOS blocks its first launch.
    Open it once, then allow it in:
      System Settings > Privacy & Security > Open Anyway

    It also needs two permissions in System Settings > Privacy & Security:
      Input Monitoring
      System & App Protection Override (macOS 27.3 and later)
        Called "Device Control and Data Access" on macOS 27.0 to 27.2,
        and "Accessibility" on macOS 26 and earlier.
    If OpenTabletDriver is already listed there, remove it first.

    The second one gives the app full control of your Mac and access to your
    data, so only allow it if you trust this build.
  EOS
end
