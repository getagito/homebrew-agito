class Agito < Formula
  desc "Sends coding agent status from Herdr and tmux to Agito push notifications"
  homepage "https://getagito.dev"
  version "0.14.4"

  on_macos do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.14.4/agito-0.14.4-aarch64-apple-darwin.tar.gz"
      sha256 "369109b290352c337146bff62da176ddd43eda5bae46708425bec4afa18e4c3a"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.14.4/agito-0.14.4-x86_64-apple-darwin.tar.gz"
      sha256 "5990e022983e2e424e6ff16611dd54d43fe806f668d0f6c8011307ee1f466fe9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.14.4/agito-0.14.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "868b56a9536a6d4e81641163da3812ecdda68a361f489787d162a1c83eb1e146"
    end
    on_intel do
      url "https://github.com/getagito/homebrew-agito/releases/download/agito-v0.14.4/agito-0.14.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4c09d439006e0440443f127675843a9648dae0e17853f60d1c9ea38495830e9d"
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
