class Tsshd < Formula
  desc "UDP-based SSH server with roaming support"
  homepage "https://trzsz.github.io/tsshd"
  url "https://github.com/trzsz/tsshd/archive/refs/tags/v0.1.11.tar.gz"
  sha256 "60319f03c32f63edab931ea95abbd515f34d82fe2cd961e633eae8a609d8beea"
  license "MIT"

  bottle do
    manifest_sha256 "cbcc7480e3eae43608f7b66288234ec46751542dbb512ad253934b18dd27f2af"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acf91f65451a59ae2f0f46386261206fac63146a014605aa0fc04092f6dbe4d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acf91f65451a59ae2f0f46386261206fac63146a014605aa0fc04092f6dbe4d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "acf91f65451a59ae2f0f46386261206fac63146a014605aa0fc04092f6dbe4d3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bf83af76392488d10d0f180a12eb493b0ed1d98775a25cc2726c817997050b32"
    sha256 cellar: :any,                 x86_64_linux:      "599a0b4292e403f381eda0c34dd27f68f27be0767488f1b40e77dec51e80307d"
  end

  depends_on "go" => :build

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/tsshd"
    man1.install "tsshd.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tsshd -v")

    assert_match "KCP", shell_output("#{bin}/tsshd --kcp")
    assert_match "TCP", shell_output("#{bin}/tsshd --tcp")
    assert_match "QUIC", shell_output("#{bin}/tsshd --mtu 1200")
  end
end
