cask "headless-mic" do
  version "0.1.0"
  sha256 "0138d14e143b4084e87c30ea9b02ed21712f98bc3f1095864aed331ae32b5a7c"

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
