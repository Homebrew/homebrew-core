class Roborev < Formula
  desc "Background code review with AI agents"
  homepage "https://roborev.io"
  url "https://github.com/kenn-io/roborev/releases/download/v0.80.0/roborev_0.80.0_source.tar.gz"
  sha256 "bf3fa34c37943cb583f689b76b75c4e5b4ac8c867e81cde1045df642bf4d3b5d"
  license "MIT"

  bottle do
    manifest_sha256 "36e9b439f422c420f0487fb13cbab90767401152a4bb983eb3d224e45d840526"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4ae9b682712bcdae66cf75a66b0c94fc78041f05fc4de2ec3eb2288b3f83f2c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4a7d9825610dfa69832712ad3074f366bdef41110046d6122548ed03e07783a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e467c1ae255ae4a98e73977fcc5fec536bb3360e2656e0f3ef5bd705376b3bf3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd02c010d64aa5d8462ee0fe61d04648c1b1ccb30cb30859e363827a7ebbce43"
    sha256 cellar: :any,                 x86_64_linux:      "8d160364485a87a339bd565e687506f9504c9611a1a762f01836e5eed1686338"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def install
    ldflags = %W[
      -X go.kenn.io/roborev/internal/version.Version=#{version}
      -X go.kenn.io/roborev/internal/version.Distribution=homebrew
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/roborev"
  end

  service do
    run [opt_bin/"roborev", "daemon", "run"]
    keep_alive true
  end

  test do
    ENV["ROBOREV_DATA_DIR"] = testpath
    (testpath/"config.toml").write "server_addr = \"127.0.0.1:#{free_port}\"\n"

    assert_match "brew upgrade roborev", shell_output("#{bin}/roborev update 2>&1", 1)

    status = JSON.parse(shell_output("#{bin}/roborev status --json"))
    assert_equal true, status["running"]
    assert_path_exists testpath/"reviews.db"
    page = shell_output("curl -fsSL -H 'Accept: text/html' #{status.fetch("web_url")}")
    assert_match 'name="roborev-web-distribution" content="production"', page
  ensure
    system bin/"roborev", "daemon", "stop"
  end
end
