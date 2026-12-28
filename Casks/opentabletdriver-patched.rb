cask "opentabletdriver-patched" do
  arch arm: "arm64", intel: "x64"

  version "0.6.8.1.1"
  sha256 arm:   "fb09b955d0150345feea2f10a59f2d31d99c7d3a472ab8d14749ace478b3afeb",
         intel: "b0e145ce70f91ed299981839a81b46b94fdd524dc54eaeee82bd65cd6817dd87"

  url "https://github.com/nyouna/OpenTabletDriver/releases/download/v#{version}/OpenTabletDriver-#{version}_osx-#{arch}.tar.gz"
  name "OpenTabletDriver (patched)"
  desc "Graphics tablet driver, unofficial build with the F13 to F19 keys"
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
    This is an unofficial build of OpenTabletDriver 0.6.8.1. It only adds the
    F13 to F19 keys to bindings, which the official version lacks on macOS:
      https://github.com/OpenTabletDriver/OpenTabletDriver/pull/5416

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
