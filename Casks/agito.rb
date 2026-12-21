cask "agito" do
  version "1.7,202612212340"
  sha256 arm: "4d18236b75a46fc7316ff352c7d33db073abaa0a65a3b01b51c4f5c8c9918a66", intel: "e58f5db2866409fa140df1a6c24be0210b7e91b044aa938dfad664ef34de481a"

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
