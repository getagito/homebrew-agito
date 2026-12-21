cask "agito" do
  version "1.7,202612211720"
  sha256 arm: "f69a6a769d18206abefdb45748b7f9560dd94c00a6a1761621b430be08083cac", intel: "ccb15b82a8a735634e1a45b44307e039c6999110c00c654436207b08e26360c5"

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
