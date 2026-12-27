class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.48.tar.gz"
  sha256 "9df98ae65c5d2a7596c40a808266b5a903338be9ea6b445fc1e65a17d996f00d"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2fdbd8c8c2e7b6706628eb8e338abb68078e6990ea06ddb0ba2b01fedeb0a1dc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b46b496c90cb96c2d1f57fc47dbd27d82ff600b0cfd146bcf3536325736885c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b46b496c90cb96c2d1f57fc47dbd27d82ff600b0cfd146bcf3536325736885c0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b46b496c90cb96c2d1f57fc47dbd27d82ff600b0cfd146bcf3536325736885c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1ca5585cf77fbc70265a3d4dd898f30511117b6d5bff443e3f4e0e8b51e1b5e0"
    sha256 cellar: :any,                 x86_64_linux:      "1375777d8efa9f3f907c4865fbd16ea26fb1e0afa9e827ba70a491f87f26af8b"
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
