class Agito < Formula
  desc "Sends coding agent status from Herdr and tmux to Agito push notifications"
  homepage "https://getagito.dev"
  version "0.12.0"

  on_macos do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.12.0/agito-0.12.0-aarch64-apple-darwin.tar.gz"
      sha256 "3b720def4db7463c5e8650d2664218366ba36132a132780dc72d42fc74f8b6c5"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.12.0/agito-0.12.0-x86_64-apple-darwin.tar.gz"
      sha256 "3b95806ea02ad2f68b3b84b70a2869681135b57ab9518afd1d569cddcefd53b4"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.12.0/agito-0.12.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "bb3fd77fb3a34aff58d22372a4bcaab621397484f4e25c2056f89552c7fb7f07"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.12.0/agito-0.12.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "01782f28ad36c8605bca96f5da041cfeeb580711cc2eb85ba2a83cab2f5ab9b2"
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
