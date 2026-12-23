cask "headless-mic" do
  version "0.1.0"
  sha256 "8e6ff3e243f9492ac04bbd9a78255ea233a46e111ad4ae578dde7594f712e781"

  url "https://github.com/MichaelBehle/headless-mic/releases/download/v#{version}/Headless-Mic.dmg"
  name "Headless Mic"
  desc "Use an iPhone as a wireless microphone on a Mac without a built-in one"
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
