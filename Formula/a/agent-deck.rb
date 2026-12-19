class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.46.tar.gz"
  sha256 "5c8913bc220a92f8693d9b85a3df1168c3a27bc2473130e34f3d5e8642d7e48c"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9946b882554f8dcfb03ec073e4f6967570f9d9547eebc8b60aafc01ef8d21168"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1424325ff4aae024caf8bb522b3bab739f017f03ab28567a24510e05e3458278"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1424325ff4aae024caf8bb522b3bab739f017f03ab28567a24510e05e3458278"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1424325ff4aae024caf8bb522b3bab739f017f03ab28567a24510e05e3458278"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dcca6466c1c18a7af314019dd154c0cdfd77af69fa5883461e948ac34fc33743"
    sha256 cellar: :any,                 x86_64_linux:      "f724c3ad739380cfd3eaece0a34dc191637139eaff763255373d6c634c185a21"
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
