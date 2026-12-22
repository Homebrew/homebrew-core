class Roborev < Formula
  desc "Background code review with AI agents"
  homepage "https://roborev.io"
  url "https://github.com/kenn-io/roborev/releases/download/v0.79.0/roborev_0.79.0_source.tar.gz"
  sha256 "a3d448eeef1dff39ccd6801ef299956594fee1b8fe417478f05b08cc6816ecc9"
  license "MIT"

  bottle do
    manifest_sha256 "19afa7ef74cd7956c5d2647060d2d2c7a943056efed7e6b680bffb5f67fa13a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "068c1e80a3b5b3dcf8966cc444fac13110c9df1e3411c19e83b31d23c3f2e520"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "24b2490c1c13edfde495780c786fa1dc75dc1285fa52063bfbe55b07cbf980cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0b93f75bd7d199907315606122dd2e99790f9e38a74f24d9b658c1ee6d74ad0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "627053a32392164c5821c20add6cd05cdf99e48961c2f239c16d2b1f8be70225"
    sha256 cellar: :any,                 x86_64_linux:      "2ea4c688d754894a9350fd0c7bd78fffee5c1d885a2df2b79285ae0a17b1a7a9"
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
