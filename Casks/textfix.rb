cask "textfix" do
  version "1.8.0"
  sha256 "a9be3cf49bb18d55ef8516c093fcf1aa83562b45cdb9d0f492dc8edb8fb0efb7"

  url "https://github.com/Turtlecute33/TextFix/releases/download/v#{version}/TextFix-macos-universal.zip"
  name "TextFix"
  desc "Fix the text in any text box with one hotkey and your own AI key"
  homepage "https://github.com/Turtlecute33/TextFix"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "TextFix.app"

  uninstall quit: "com.turtlecute33.textfix"

  # The script deletes the API keys (one item per provider) from the login Keychain. Exit status 44
  # means that no item is left. Any other error means that the Keychain refused: tell the user.
  zap script: {
        executable:   "/bin/sh",
        args:         [
          "-c",
          "s=0; while [ $s -eq 0 ]; do " \
          "/usr/bin/security delete-generic-password -s com.turtlecute33.textfix >/dev/null 2>&1; s=$?; done; " \
          "[ $s -eq 44 ] || echo 'TextFix: the login Keychain did not delete the API keys. " \
          "Delete the items com.turtlecute33.textfix in Keychain Access.' >&2",
        ],
        must_succeed: false,
      },
      trash:  [
        "~/Library/Application Support/TextFix",
        "~/Library/Logs/TextFix",
      ]

  caveats <<~EOS
    TextFix needs Accessibility permission:
      System Settings > Privacy & Security > Accessibility

    Releases from 1.7.0 on share one signing certificate, so the permission stays after an
    upgrade. After the upgrade from 1.6.x or older, remove the old TextFix entry in that list
    with the minus button, and add the new one.
  EOS
end
