class AnycableGo < Formula
  desc "WebSocket server with action cable protocol"
  homepage "https://anycable.io"
  url "https://github.com/anycable/anycable/archive/refs/tags/v1.6.23.tar.gz"
  sha256 "35de0b0f73398c62466bcfd9d13d0c1c931d77eb7fae3ac8559f7c80d17a2d21"
  license "MIT"
  head "https://github.com/anycable/anycable.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b9c09929ab1ec9420cd2c1b852d375f4691f485013e20e73ede59dc05be31f3f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c86e6d6436b0e9743c13bd7adf0540afd866e1ef79afa35d718a72e6fa78562f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c86e6d6436b0e9743c13bd7adf0540afd866e1ef79afa35d718a72e6fa78562f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c86e6d6436b0e9743c13bd7adf0540afd866e1ef79afa35d718a72e6fa78562f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c3156aea81cf632120205e14f55cd6ff31029441596c6a233bd4ed6da149e6f"
    sha256 cellar: :any,                 x86_64_linux:      "e56b77e271599372cb13a33c7ae0fb54632b42590e6ab9f8c2274fd2e27a7581"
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
