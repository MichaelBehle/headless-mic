cask "headless-mic" do
  version "0.1.0"
  sha256 "23dbac96f31b2e58e48b4ac25935634677a4690c03ab3452b437244c415f429e"

  url "https://github.com/MichaelBehle/headless-mic/releases/download/v#{version}/Headless-Mic.dmg"
  name "Headless Mic"
  desc "Use an iPhone as a wireless microphone on computers without a built-in one"
  homepage "https://github.com/MichaelBehle/headless-mic"

  depends_on macos: :sonoma

  app "Headless Mic.app"
  binary "#{appdir}/Headless Mic.app/Contents/MacOS/headless-mic"

  uninstall launchctl: "io.github.michaelbehle.headless-mic.agent",
            quit:      "io.github.michaelbehle.headless-mic"

  zap trash: "~/Library/Preferences/io.github.michaelbehle.headless-mic.plist"

  caveats <<~EOS
    To turn on the microphone, open Headless Mic or run:
      headless-mic on
  EOS
end
