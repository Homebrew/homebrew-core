class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.45.tar.gz"
  sha256 "fc9c8e31beeac2fbf65f9a314dc8ce8b3a9ce3b87c60bcf8c615d49b08465780"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "22a16b48e5bfdcba9d9c2f9cbf3acb62de3f2ca2e634446a02ce17fe3ef36174"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "590312a215164307d421a4ded1c32a0a6b8d72d88f84aa9c390fe0d1cadb84fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "590312a215164307d421a4ded1c32a0a6b8d72d88f84aa9c390fe0d1cadb84fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "590312a215164307d421a4ded1c32a0a6b8d72d88f84aa9c390fe0d1cadb84fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e6feea5802939aec65dc6d5a2d1b2867198ee2340914110c8559da337aa7ec6"
    sha256 cellar: :any,                 x86_64_linux:      "119839a7905cfcee11c7b510a98bd6d10b796852e6f2d03d918a7a104dc93712"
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
