cask "euphony" do
  version "1.0.7"
  sha256 "11d71184dae7c068b86e10a6e8a86a8fc242f4ed8c1ee27f0dd835cecd3484d4"

  url "https://github.com/MohammedNihadv/Euphony/releases/download/v#{version}/euphony-macos.dmg"
  name "Euphony"
  desc "Open-source, ad-free Neo-Brutalist music streaming client and player"
  homepage "https://euphony.fedaration.in/"

  livecheck do
    url :url
    strategy :github_latest
  end

  app "euphony.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-cr", "#{appdir}/euphony.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Application Support/com.mhdni.euphony",
    "~/Library/Caches/com.mhdni.euphony",
    "~/Library/Preferences/com.mhdni.euphony.plist",
    "~/Library/Saved Application State/com.mhdni.euphony.savedState",
  ]
end
