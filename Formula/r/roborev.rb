class Roborev < Formula
  desc "Background code review with AI agents"
  homepage "https://roborev.io"
  url "https://github.com/kenn-io/roborev/releases/download/v0.77.0/roborev_0.77.0_source.tar.gz"
  sha256 "44b81d73f51d0db991a820a5de63da0ae0d6f29593cdfb0d6e33b7a282216e95"
  license "MIT"

  bottle do
    manifest_sha256 "0c16619e8cb2c0e9456033ff144c7df6d2528f46ed0e7a26b7b85cfa27aac956"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b2a6f2527c06c0ba7ef6cc253f6139fa868489f404a51676a4bbd44dd9e0071"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "68bb5ff8245da0d9c88b62afc1206fe7991ac1ab2d986cadd375061869a9547c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "904312177121f54a8330df5e2208080229ee57031c5d2f3860c5098e98140e58"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "be1d118b6ca2f8cbf6c0e1f779b07055f4b16bca30807d6ebb3ae81fd66ab76a"
    sha256 cellar: :any,                 x86_64_linux:      "5bc07775e7a15233f73675ab65f99dddc1c11564e938bf2d67f5e529d62e5867"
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
