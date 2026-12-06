class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.43.tar.gz"
  sha256 "3d08571f0ce36005d2f13bc3b18f3a4b2fdd82f9fa31adcd5706b65508afbf14"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "479daaddff056b984d6ddf17829da5b70bd95e353813b4219dbd08d03c840346"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "57e6d982a9d97038f325c4eacb89482d5e9c54adbcdbded79356e90cd726e36e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57e6d982a9d97038f325c4eacb89482d5e9c54adbcdbded79356e90cd726e36e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57e6d982a9d97038f325c4eacb89482d5e9c54adbcdbded79356e90cd726e36e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c86d2f3c6623463c3f3a3ecea9ca252cfcdc836f0e300a2cb7e32c8f6bc6eaae"
    sha256 cellar: :any,                 x86_64_linux:      "2e353be36db724dbcf622f74816ae5dc7337c2bb642a5f89b059faad6a7155c1"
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
