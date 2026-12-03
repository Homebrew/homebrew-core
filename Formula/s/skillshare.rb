class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.37.0.tar.gz"
  sha256 "c42cff1d77c611e946ba80fa431515ecd28adec178b37b3f7da564329dede019"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "16e8500e9a510d025d600b15114ffa808c8f3a0151713eff32f2c93d07e69020"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6014068ff2a4d869b728f2b631ef86123f2e123cd0c6bc715b92ab88fcea6634"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6014068ff2a4d869b728f2b631ef86123f2e123cd0c6bc715b92ab88fcea6634"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6014068ff2a4d869b728f2b631ef86123f2e123cd0c6bc715b92ab88fcea6634"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "82dd9aa26c3e6f2e221480b1051fc72f4a5b3b13695b53e28d3b67010deb553e"
    sha256 cellar: :any,                 x86_64_linux:      "36ffae68967ade44ab464a2587235dc457ea9cc40492c934924226ee5633294f"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Avoid building web UI
    ui_path = "internal/server/dist"
    mkdir_p ui_path
    (buildpath/"#{ui_path}/index.html").write "<!DOCTYPE html><html><body><h1>UI not built</h1></body></html>"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/skillshare"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skillshare version")

    assert_match "config not found", shell_output("#{bin}/skillshare sync 2>&1", 1)
  end
end
