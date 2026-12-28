class KamalProxy < Formula
  desc "Lightweight proxy server for Kamal"
  homepage "https://kamal-deploy.org/"
  url "https://github.com/basecamp/kamal-proxy/archive/refs/tags/v0.10.5.tar.gz"
  sha256 "630a82c112601ca78cf03f009f815221874cbbfa7698caa37dd8ba689dddcacf"
  license "MIT"
  head "https://github.com/basecamp/kamal-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "c251bb5da6d04b4a95a898430c58cb970e5afe598533041b71408202b868e03d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "233989bb1a48d335fb5208c07afbd7b7b7578bd9fff30ea8bbe25a0d4e51130c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f18189168767f1751110369c503130a6631a7fbdcb8e57145014fe96ade7bc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b0060fffb6c63adbe0cbfb9e133dad100cd9faa5f14131ee5e8e29033567d15a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0ff2690e57c2b1f3c6879da26d5df2b71a8f60d0fd7cc4acb428b5d1a7e147c4"
    sha256 cellar: :any,                 x86_64_linux:      "171838f0407c2fee8883eea233c77b8eac2ba1ef1d1d568c4c219ce7e0a8ed06"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/kamal-proxy"
  end

  test do
    assert_match "HTTP proxy for zero downtime deployments", shell_output(bin/"kamal-proxy")

    read, write = IO.pipe
    port = free_port
    with_test_process(bin/"kamal-proxy", "run", "--http-port=#{port}", out: write, signal: "HUP") do
      system "curl -A 'HOMEBREW' http://localhost:#{port} > /dev/null 2>&1"
      sleep 2

      output = read.gets
      assert_match "Starting kamal-proxy", output
    end
  end
end
