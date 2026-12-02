class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.42.tar.gz"
  sha256 "483c0cda0887695359c67525ce808292f3eca57731cce3b962f3a51ad3117471"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "642a129a5246ec8654021ea668134fdad9f44c2b3714ba07f339c97152a2a282"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "65e56d08b0e03749941eec1464aab68cd6e68c897e59687d6ca887f328ae5639"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "65e56d08b0e03749941eec1464aab68cd6e68c897e59687d6ca887f328ae5639"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "65e56d08b0e03749941eec1464aab68cd6e68c897e59687d6ca887f328ae5639"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d2547296a50e3006bfc813aa59ea84cb2e175ccbf0c6362548c7a408c8c07c59"
    sha256 cellar: :any,                 x86_64_linux:      "c954dc9a953af2da9cd2f25f2b237dea38dbc03dacebc3b8843b6887ea1e4e79"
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
