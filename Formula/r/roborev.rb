class Roborev < Formula
  desc "Background code review with AI agents"
  homepage "https://roborev.io"
  url "https://github.com/kenn-io/roborev/releases/download/v0.78.0/roborev_0.78.0_source.tar.gz"
  sha256 "bc524d4d5fe9e56a8401b95734aa23654c4f8f6ae3da04941672bea0efa3b436"
  license "MIT"

  bottle do
    manifest_sha256 "69bf3ae63b14c6ca503dba01525714fd90eba73a467ab4c355584311c6bdf5f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9062cebeae0484aaf513320d826da24d2f441e0ba577d31709013ecfe5dc362"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ffa0bd89a7aaddb15bc32c7c7c4be14d2106c56991ccb9535dc0d572329741c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c752157001c89d270c8a732a0fa735fd7d4679e0b757e5258e0e44571fcd7bf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "490cab60f0d3a463c30bd3235aa2e2753b5ed1b0c2dbcf4cc3bc0ec2369e7b54"
    sha256 cellar: :any,                 x86_64_linux:      "20cfb0e5f2baf8d616c80e290b42ea3c123afefaeb71f241bfbbe36af0b0e4d2"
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
