class Zshireki < Formula
  desc "Inline Zsh history search widget replacing Ctrl+R"
  homepage "https://zshireki.zthxxx.me"
  url "https://github.com/zthxxx/zshireki/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "b8c50427c15fb3a28a1013f759a39d93f0c6e684e7dbbb44c96622deaa07ceb6"
  license "MIT"
  head "https://github.com/zthxxx/zshireki.git", branch: "main"

  bottle do
    manifest_sha256 "67646b2668bf77a0c3edf5b9c45993d161b59cc0830a0863458ef2759693a59b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd052a709e14087eca208ffa1cbd892762952dc21b9930795549a7fc1fb94a0c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd052a709e14087eca208ffa1cbd892762952dc21b9930795549a7fc1fb94a0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd052a709e14087eca208ffa1cbd892762952dc21b9930795549a7fc1fb94a0c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7dccc707135a029c7d7ee57c90c106dfc113071f8fcc8aea562d921fdd216255"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "808c4d097b76c325838b2f70cefafa55d81f6a18a2ec6a0c9016955f66c776b6"
  end

  depends_on "go" => :build

  uses_from_macos "zsh" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/zthxxx/zshireki/internal/version.version=#{version}
      -X github.com/zthxxx/zshireki/internal/version.commit=#{tap.user}
      -X github.com/zthxxx/zshireki/internal/version.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/zshireki"
    pkgshare.install "plugin/zshireki.plugin.zsh"

    # Keeps `autoload -U history_enquire; history_enquire` from the former
    # zsh-history-enquirer caveats working after the rename.
    (zsh_function/"history_enquire").write <<~ZSH
      source "#{opt_pkgshare}/zshireki.plugin.zsh"
    ZSH
  end

  def caveats
    <<~EOS
      To enable zshireki in ~/.zshrc, run:
        zshireki setup

      Or add this line to ~/.zshrc manually:
        source "#{opt_pkgshare}/zshireki.plugin.zsh"

      If ~/.zshrc still has the zsh-history-enquirer lines
        autoload -U history_enquire
        history_enquire
      they keep working and now load zshireki; `zshireki setup` replaces them.

      Before `brew uninstall zshireki`, run `zshireki uninstall-self` to remove its ~/.zshrc block.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zshireki --version")

    widget = shell_output("zsh -fc 'fpath=(#{zsh_function} $fpath); " \
                          "autoload -U history_enquire; history_enquire; bindkey \"^R\"'")
    assert_match "_zshireki_widget", widget

    (testpath/".zsh_history").write <<~EOS
      echo homebrew
      ls -la
      git status
    EOS
    ENV["HISTFILE"] = testpath/".zsh_history"
    output_log = testpath/"output.log"

    require "pty"
    require "expect"
    require "io/console"

    PTY.spawn(bin/"zshireki", "--no-color", "--", "brew", [:out, :err] => output_log.to_s) do |r, w, pid|
      r.winsize = [24, 80]
      refute_nil r.expect("echo homebrew", 10), "expected the filtered history"
      w.write "\r"
      begin
        r.read
      rescue Errno::EIO
        # GNU/Linux raises EIO when read is done on closed pty
      end
    ensure
      Process.kill "KILL", pid
      Process.wait pid
    end
    assert_equal "echo homebrew\n", output_log.read
  end
end
