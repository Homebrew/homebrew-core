class StripeMock < Formula
  desc "Mock HTTP server that responds like the real Stripe API"
  homepage "https://github.com/stripe/stripe-mock"
  url "https://github.com/stripe/stripe-mock/archive/refs/tags/v0.208.0.tar.gz"
  sha256 "6b05d12072d8c375131fe63ebb877310535d16380a23ca46f23fd870677f7f9b"
  license "MIT"

  bottle do
    manifest_sha256 "04605cd5ba267907a754ded8c3f9b65dc8ab588aeef0f55279af03e9d8d8df29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d1773a78974ab0c365a1da715716fd2f4261f898fb6e0f6cdd59a95c0723d78"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d1773a78974ab0c365a1da715716fd2f4261f898fb6e0f6cdd59a95c0723d78"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d1773a78974ab0c365a1da715716fd2f4261f898fb6e0f6cdd59a95c0723d78"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "031e49383daccc8a4fad7bb3a01573b4e9170e4f3f0506d5c3583cee7fce6d0f"
    sha256 cellar: :any,                 x86_64_linux:      "85b50384ec36bd5d9d05ffe049c3c0bd1f77e1570096a03367c69547d891a034"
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
