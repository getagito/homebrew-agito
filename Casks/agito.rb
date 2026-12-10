cask "agito" do
  version "1.7,202612101957"
  sha256 arm: "4e0b62ac3ae8cbfd293f4eab14fc11b75486d4904abc4d12438b1728ee4359b1", intel: "893d8ae0cbbc0a8b4e6de1de5fa477d6a33e0500521ab06aa02771f5b61f07c5"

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
