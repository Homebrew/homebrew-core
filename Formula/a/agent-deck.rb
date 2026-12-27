class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.47.tar.gz"
  sha256 "63a15b501190d2d5bf0a6c6707ca4786eb714c42067473abc96a7b7cb89309ed"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cd5bf6f6621518d634e88a6a7d1a132aab71d3c98e44394102d02daf761eac80"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89dfa119918f93547c051adbed1c947a185cf448e0e1da8d33219c096afbbe63"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89dfa119918f93547c051adbed1c947a185cf448e0e1da8d33219c096afbbe63"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "89dfa119918f93547c051adbed1c947a185cf448e0e1da8d33219c096afbbe63"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2efb0b7a58f98aa72a2f8dfe22831755e993c4cd9624412880e41d0ad9e2fa0c"
    sha256 cellar: :any,                 x86_64_linux:      "4010c7a63e6fd72fe2345590ebba670ee1994956a9767d353d39aeb9873db127"
  end

  depends_on "go" => :build
  depends_on "tmux"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/agent-deck"
    generate_completions_from_executable(bin/"agent-deck", "completion")
  end

  service do
    run [opt_bin/"agent-deck", "web", "--no-tui", "--listen", "127.0.0.1:8420"]
    log_path var/"log/agent-deck.log"
    error_log_path var/"log/agent-deck.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agent-deck --version")

    system bin/"agent-deck", "profile", "create", "homebrew-test"
    assert_match "homebrew-test", shell_output("#{bin}/agent-deck profile list")
  end
end
