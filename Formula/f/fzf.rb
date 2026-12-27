class Fzf < Formula
  desc "Command-line fuzzy finder written in Go"
  homepage "https://junegunn.github.io/fzf/"
  url "https://github.com/junegunn/fzf/archive/refs/tags/v0.77.0.tar.gz"
  sha256 "80f2bf5b5f26ce39958de421f7c757a4ec1b42c365de037349b0acc101449f12"
  license "MIT"
  compatibility_version 1
  head "https://github.com/junegunn/fzf.git", branch: "master"

  bottle do
    manifest_sha256 "753277509edd3e47c0f3ed47d777c102ea191abe688c472baf683cd27df96ee0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9d6a7bd15b739ca08fe7a0f539981cc9ac9d82f1e14e86814a2c76d7e978ac0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e9d6a7bd15b739ca08fe7a0f539981cc9ac9d82f1e14e86814a2c76d7e978ac0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e9d6a7bd15b739ca08fe7a0f539981cc9ac9d82f1e14e86814a2c76d7e978ac0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "badd041ae38ff47ee23f472c661697eb61b3302e4926d2705571337310d5137f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "56ead383e6e2c9ac327988993aca299dcd77a54e2c2ff5ad54b42d541c7ecceb"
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
