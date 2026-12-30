class AnycableGo < Formula
  desc "WebSocket server with action cable protocol"
  homepage "https://anycable.io"
  url "https://github.com/anycable/anycable/archive/refs/tags/v1.6.24.tar.gz"
  sha256 "8be04a1363b7db51b348956e5ec2d895ccdd9e68474a575c64bcf8e95d7f378d"
  license "MIT"
  head "https://github.com/anycable/anycable.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "888d50277abf6cd4cf0f3f442b2904cf945545a93eb011d055b7d2fbe66f9619"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e93cefc57c9c1dc91a7953e4ca1b0c0716333fafabd4607b0e20e804135d64f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e93cefc57c9c1dc91a7953e4ca1b0c0716333fafabd4607b0e20e804135d64f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e93cefc57c9c1dc91a7953e4ca1b0c0716333fafabd4607b0e20e804135d64f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cb3bee9261342956c66cd677ee9f91e94e7d2a44aa3d353376e3a746940ce403"
    sha256 cellar: :any,                 x86_64_linux:      "386a3cc76e3c9a7cefa396127c52ad9a623321a20b029790de69b98ce19ec195"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = if build.head?
      "-X github.com/anycable/anycable/utils.sha=#{version.commit}"
    else
      "-X github.com/anycable/anycable/utils.version=#{version}"
    end

    system "go", "build", *std_go_args(ldflags:), "./cmd/anycable-go"
  end

  test do
    port = free_port
    with_test_process(bin/"anycable-go", "--host=127.0.0.1", "--port=#{port}") do
      output = shell_output("curl -sSI --retry 5 --retry-connrefused --retry-delay 1 http://127.0.0.1:#{port}/health")
      assert_match "200 OK", output
    end
  end
end
