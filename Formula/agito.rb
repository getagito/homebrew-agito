class Agito < Formula
  desc "Sends coding agent status from Herdr and tmux to Agito push notifications"
  homepage "https://getagito.dev"
  version "0.16.0"

  on_macos do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.16.0/agito-0.16.0-aarch64-apple-darwin.tar.gz"
      sha256 "d1a736abc65bdb288a7d124be71d4412310f6ed50188576fcdd629780c723c5b"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.16.0/agito-0.16.0-x86_64-apple-darwin.tar.gz"
      sha256 "2d80f58e22ed95d59544aea3b451e523356f355d95cf3cc083f5d8172c7dfc2d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.16.0/agito-0.16.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2215f9a06edf7f428022da54a6865699f3dd3da6b2bb82cac6718ab1183b40e7"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.16.0/agito-0.16.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1e9bed51aaff60c932c381b45a6809052bf2fddda761316dead262e725261d07"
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
