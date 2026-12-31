class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.24.0.tar.gz"
  sha256 "309e228d0962d70224151e5a3dc47cd744b98157fba21a8349016b6ee7140c48"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "e531f51a847edd8432b7d4e03bd9d387d818c5f654911abdf0a6f3766d8cefd7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56c79a370f0bdf11fc2b8a3331736de65253217d25ee24ef4f2a7318ea623a20"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "56c79a370f0bdf11fc2b8a3331736de65253217d25ee24ef4f2a7318ea623a20"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56c79a370f0bdf11fc2b8a3331736de65253217d25ee24ef4f2a7318ea623a20"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "29ad232a858ee3fec496db7f228243006c7f5e1dbac2ff71ac2603708017d01c"
    sha256 cellar: :any,                 x86_64_linux:      "06affe9fa223ec709409395145940ace200f4aa80b1c70369e5766d78ce14fdc"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
