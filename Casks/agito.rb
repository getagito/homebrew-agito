cask "agito" do
  version "1.7,202612092048"
  sha256 "a52c9fbe55ef27f586b9a359461dfe11e2a34da5a3cc18b15eff7de13d31c4dd"

  url "https://github.com/getagito/homebrew-agito/releases/download/agito-mac-v#{version.csv.first}-#{version.csv.second}/Agito-#{version.csv.first}-#{version.csv.second}-arm64.dmg"
  name "Agito"
  desc "SSH terminal for AI coding agents on herdr and tmux"
  homepage "https://getagito.dev"

  auto_updates true
  depends_on macos: :sequoia
  depends_on arch: :arm64

  app "Agito.app"

  zap trash: [
    "~/Library/Caches/dev.agito.app",
    "~/Library/HTTPStorages/dev.agito.app",
    "~/Library/Preferences/dev.agito.app.plist",
    "~/Library/Saved Application State/dev.agito.app.savedState",
  ]
end
