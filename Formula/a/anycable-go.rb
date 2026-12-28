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
    manifest_sha256 "a3b116e09cd181c1a05460974473f98098cb8abf47d6fc1c6e8b853f11385e79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7266915c9463675bd95964caab6c341054cc9cf9864e896e8590c523094c6028"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7266915c9463675bd95964caab6c341054cc9cf9864e896e8590c523094c6028"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7266915c9463675bd95964caab6c341054cc9cf9864e896e8590c523094c6028"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "29c0e9507767f4fb12869ea31e9c4de344b70647296c3bbcc47830e4c8d22acf"
    sha256 cellar: :any,                 x86_64_linux:      "87ab1a0a2ca26ca2121c9c9640492fa10b77164b9f907c9e47b6a6dd37598dfe"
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
