class StripeMock < Formula
  desc "Mock HTTP server that responds like the real Stripe API"
  homepage "https://github.com/stripe/stripe-mock"
  url "https://github.com/stripe/stripe-mock/archive/refs/tags/v0.208.0.tar.gz"
  sha256 "6b05d12072d8c375131fe63ebb877310535d16380a23ca46f23fd870677f7f9b"
  license "MIT"

  bottle do
    manifest_sha256 "67b2b8958f3bf5998cfa07a43103fbf24e762ccaf56c6b189e07943d75755324"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a341f875f42f72951d1452926f1b4a9249ca60b7482c1c94269e705b6f6f4aa0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a341f875f42f72951d1452926f1b4a9249ca60b7482c1c94269e705b6f6f4aa0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a341f875f42f72951d1452926f1b4a9249ca60b7482c1c94269e705b6f6f4aa0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "271f4dbdb3ea71da7ed880e038784d932b9965e9dec72beb8abbc856af330c88"
    sha256 cellar: :any,                 x86_64_linux:      "eb47023f8400ef4c03a6ac393a0a3033d17af4b937e97ef32999183aa6ffa72f"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  service do
    run [opt_bin/"stripe-mock", "-http-port", "12111", "-https-port", "12112"]
    keep_alive successful_exit: false
    working_dir var
    log_path var/"log/stripe-mock.log"
    error_log_path var/"log/stripe-mock.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stripe-mock version")

    sock = testpath/"stripe-mock.sock"
    pid = spawn(bin/"stripe-mock", "-http-unix", sock)

    sleep 5
    assert_path_exists sock
    assert_predicate sock, :socket?
  ensure
    Process.kill "TERM", pid
  end
end
