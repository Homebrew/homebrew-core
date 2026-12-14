class Fzf < Formula
  desc "Command-line fuzzy finder written in Go"
  homepage "https://junegunn.github.io/fzf/"
  url "https://github.com/junegunn/fzf/archive/refs/tags/v0.76.0.tar.gz"
  sha256 "9e2d0314b6c580c56a64c23cafa652a61df43ca6682b8dcdc8f03187f452a811"
  license "MIT"
  compatibility_version 1
  head "https://github.com/junegunn/fzf.git", branch: "master"

  bottle do
    manifest_sha256 "7743ae94b2f5234576e909c0cc0f7b9a976a3de2817ca73046b5d0d2e298e7ff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "adcce72e6db2c6f34ae0cb1bdb0e6a9e0c98a00cacc9c392dc6c098f8525e19d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "adcce72e6db2c6f34ae0cb1bdb0e6a9e0c98a00cacc9c392dc6c098f8525e19d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "adcce72e6db2c6f34ae0cb1bdb0e6a9e0c98a00cacc9c392dc6c098f8525e19d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c765feda3dfeaf7900387cce9bff1fa67f4cf7c33a983fe676917cfc13ac6c8b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "19cd4ae51c978130fe924916eedaa3a04389bda86b6141df610a028096f48900"
  end

  depends_on "go" => :build

  uses_from_macos "ncurses"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = %W[
      -X main.version=#{version}
      -X main.revision=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:)
    man1.install "man/man1/fzf.1", "man/man1/fzf-tmux.1"
    bin.install "bin/fzf-tmux"
    bin.install "bin/fzf-preview.sh"

    # Please don't install these into standard locations (e.g. `zsh_completion`, etc.)
    # See: https://github.com/Homebrew/homebrew-core/pull/137432
    #      https://github.com/Homebrew/legacy-homebrew/pull/27348
    #      https://github.com/Homebrew/homebrew-core/pull/70543
    prefix.install "install", "uninstall"
    (prefix/"shell").install %w[bash zsh fish].map { |s| "shell/key-bindings.#{s}" }
    (prefix/"shell").install %w[bash zsh].map { |s| "shell/completion.#{s}" }
    (prefix/"plugin").install "plugin/fzf.vim"
  end

  def caveats
    <<~EOS
      To set up shell integration, see:
        https://github.com/junegunn/fzf#setting-up-shell-integration
      To use fzf in Vim, add the following line to your .vimrc:
        set rtp+=#{opt_prefix}
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fzf --version")

    (testpath/"list").write %w[hello world].join($INPUT_RECORD_SEPARATOR)
    assert_equal "world", pipe_output("#{bin}/fzf -f wld", (testpath/"list").read).chomp
  end
end
