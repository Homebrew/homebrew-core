class ChiselTunnel < Formula
  desc "Fast TCP/UDP tunnel over HTTP"
  homepage "https://github.com/jpillora/chisel"
  url "https://github.com/jpillora/chisel/archive/refs/tags/v1.13.1.tar.gz"
  sha256 "a408c1fa3d55bd9aa05616f38e14dfb41682538038d423e19813586e429220f9"
  license "MIT"
  head "https://github.com/jpillora/chisel.git", branch: "master"

  bottle do
    manifest_sha256 "6d4c525c5cac950943808109c33e5926514045bc981616aba914878eff4d9fc9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "924c0cb4a82923d6b3055cb307ee110870b8b23de5d48c48c4095878eac416e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "924c0cb4a82923d6b3055cb307ee110870b8b23de5d48c48c4095878eac416e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "924c0cb4a82923d6b3055cb307ee110870b8b23de5d48c48c4095878eac416e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5258df780db4be2f01bf066e57313044ff5a2b25d02ca72150a25119eaabd641"
    sha256 cellar: :any,                 x86_64_linux:      "d52d272eed9efc6c7a134279664f90fe180fbfdd57ac8b08f56b7d37968349dc"
  end

  depends_on "go" => :build

  conflicts_with "chisel-ubuntu", because: "both install `chisel` binaries"
  conflicts_with "foundry", because: "both install `chisel` binaries"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/jpillora/chisel/share.BuildVersion=v#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"chisel")
  end

  test do
    server_port = free_port
    with_test_process(bin/"chisel", "server", "-p", server_port.to_s, [:out, :err] => File::NULL) do
      sleep 2
      assert_match "Connected", shell_output("curl -v 127.0.0.1:#{server_port} 2>&1")
    end
  end
end
