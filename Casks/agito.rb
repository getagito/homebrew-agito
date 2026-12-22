cask "agito" do
  version "1.7,202612222330"
  sha256 arm: "d84e3e6f6e285f6ebf8de83bcbf538d8bcc8299211080a1663492f99bc257c00", intel: "e4860ace688fa849610239b87dcce069bffdad7ac1a617dd4df80bbd439aa566"

  arch arm: "arm64", intel: "x86_64"
  url "https://github.com/getagito/homebrew-agito/releases/download/agito-mac-v#{version.csv.first}-#{version.csv.second}/Agito-#{version.csv.first}-#{version.csv.second}-#{arch}.dmg"
  name "Agito"
  desc "SSH terminal for AI coding agents on herdr and tmux"
  homepage "https://getagito.dev"

  depends_on macos: :sequoia

  app "Agito.app"

  zap trash: [
    "~/Library/Caches/dev.agito.app",
    "~/Library/HTTPStorages/dev.agito.app",
    "~/Library/Preferences/dev.agito.app.plist",
    "~/Library/Saved Application State/dev.agito.app.savedState",
  ]
end
