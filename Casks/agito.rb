cask "agito" do
  version "1.7,202612210100"
  sha256 arm: "18059a9575c43eb2b864cd594facecf864370303c6191be9e9278781410385cb", intel: "84bf5117984714822ab12fc019905d368560c28705a4372696abfd5090054fea"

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
