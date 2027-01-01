# The cask of the tap (DESIGN §13.6). The release script writes the version and the hash of the published file.
cask "ombra" do
  version "0.1.2"
  sha256 "98b0cf07209215a44fe8c58e81ab80c274d93c87b8aea16b6fb8f7d4a943bf75"

  url "https://github.com/Turtlecute33/Ombra-Mac/releases/download/v#{version}/Ombra-#{version}.pkg"
  name "Ombra"
  desc "Client for the Obscura VPN service"
  homepage "https://github.com/Turtlecute33/Ombra-Mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  pkg "Ombra-#{version}.pkg"

  # No --cleanup here: Homebrew runs these steps also at an upgrade, and the lock must stay closed (DESIGN §6.9).
  uninstall launchctl: "app.ombra.mac.daemon",
            quit:      "app.ombra.mac",
            pkgutil:   "app.ombra.mac",
            delete:    ["/Library/PrivilegedHelperTools/app.ombra.mac.daemon",
                        "/Library/PrivilegedHelperTools/app.ombra.mac.daemon.new"]

  # The state folder has the account number. The daemon and its rules are gone after this.
  zap script: {
        executable:   "/sbin/pfctl",
        args:         ["-a", "com.apple/000.ombra", "-F", "all"],
        sudo:         true,
        must_succeed: false,
      },
      delete: [
        "/Library/Application Support/Ombra",
        "/Library/Application Support/Ombra.damaged",
      ],
      trash:  "~/Library/Preferences/app.ombra.mac.plist"

  caveats <<~EOS
    Before you uninstall Ombra: disconnect, then log out.
    If this Mac has no internet after an uninstall, restart it, or run:
      sudo pfctl -a com.apple/000.ombra -F all
    If Ombra is gone and this Mac has no internet: turn off Ombra in
    System Settings > General > Login Items, then restart this Mac.
  EOS
end
