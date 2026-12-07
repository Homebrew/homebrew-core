class AgentDeck < Formula
  desc "Terminal command center for AI coding agents"
  homepage "https://github.com/asheshgoplani/agent-deck"
  url "https://github.com/asheshgoplani/agent-deck/archive/refs/tags/v1.16.44.tar.gz"
  sha256 "799bfbb132dc835dd6b9f42420047b9d9dded2b61e82664ac7e9cab47248f80e"
  license "MIT"
  head "https://github.com/asheshgoplani/agent-deck.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "19b6047a7be811fdb9f86a2f984da23159871468e5dcd16c5cab0939c8d9b98f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30231aaec6232dc3f201224b5af27b9c7ff170497eb96c215f8e998742a78759"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30231aaec6232dc3f201224b5af27b9c7ff170497eb96c215f8e998742a78759"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30231aaec6232dc3f201224b5af27b9c7ff170497eb96c215f8e998742a78759"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "722e900440d272e621a604337cc6b8c4448bfec293ca843ec2c9d33e4d437e7c"
    sha256 cellar: :any,                 x86_64_linux:      "56bf37f6d0c85dc25ae9b6892b0a585ef97e5fee6f24852f9ccef980d76f282c"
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
