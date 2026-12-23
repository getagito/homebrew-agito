class Agito < Formula
  desc "Sends coding agent status from Herdr and tmux to Agito push notifications"
  homepage "https://getagito.dev"
  version "0.15.0"

  on_macos do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.15.0/agito-0.15.0-aarch64-apple-darwin.tar.gz"
      sha256 "1113a10cf36ae2620aa13e346d4de06083c700ac85e7569000f28e21c68de565"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.15.0/agito-0.15.0-x86_64-apple-darwin.tar.gz"
      sha256 "cd7f01af34b22f1c2f4dfb82c27b4b2f97c0ff0ea809a24c8683e8cb65b770ad"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.15.0/agito-0.15.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "fd13440313993535aed2ac70e08529ef2c0e8bcecace1e33feb84f1e96c2c3f7"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.15.0/agito-0.15.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0244d77452587e314e06acb9df34429dd36a4237828d32723590395961a0ff16"
    end
  end

  def install
    bin.install "agito"
    # macOS 包里有 agito-simbridge 就一起装进 bin。Intel 包没编出来时文件不存在，跳过。
    if OS.mac?
      if (buildpath/"agito-simbridge").exist?
        bin.install "agito-simbridge"
      elsif Hardware::CPU.arm?
        odie "arm64 package is missing agito-simbridge"
      end
    end
    pkgshare.install "claude-hooks.json", "merge-claude-hooks.mjs", "THIRD-PARTY-NOTICES"
  end

  service do
    run [opt_bin/"agito", "serve"]
    keep_alive true
    # 按交互进程调度：不写时 launchd 按 daemon 起（线程 PRI 20），主机满负载时 relay 请求慢约 25 倍。
    process_type :interactive
    # 不设 RUST_LOG 时 relay 只输出 error，注册失败等 warn 会被过滤掉。
    environment_variables PATH: std_service_path_env, RUST_LOG: "warn"
    log_path var/"log/agito.log"
    error_log_path var/"log/agito.log"
  end

  def caveats
    <<~EOS
      Start the relay and keep it running in the background:
        brew services start agito

      On Linux, keep it running after you log out of SSH:
        loginctl enable-linger "$USER"

      Then add this machine in the Agito app (prints a QR code to scan with your phone):
        agito host setup

      Finally turn on notifications in the Agito app. It connects to this machine over SSH.

      Herdr sessions work without extra setup. For Claude Code running directly in tmux,
      merge the hooks into your Claude settings (prints the merged file, does not overwrite):
        node #{pkgshare}/merge-claude-hooks.mjs ~/.claude/settings.json
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agito --version")
    if OS.mac? && (bin/"agito-simbridge").exist?
      lines = shell_output("#{bin}/agito-simbridge --version").lines.map(&:strip)
      assert_match(/\Aagito-simbridge \d+\.\d+\.\d+\z/, lines.fetch(0))
      assert_match(/\Aprotocol \d+\z/, lines.fetch(1))
    end
  end
end
