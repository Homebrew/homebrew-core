class Tsshd < Formula
  desc "UDP-based SSH server with roaming support"
  homepage "https://trzsz.github.io/tsshd"
  url "https://github.com/trzsz/tsshd/archive/refs/tags/v0.1.12.tar.gz"
  sha256 "4d5d915a9ce834d0beff677e54b40a25a5743394f63567ee13fbe165d44a6383"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "1160d4df12e03f87772999bf80b3637ea9719e4b59f8f1b824dc0d42def17b2f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3d08db6245fac41b95e80d31beeb9f5f64f0756daf8e5e4c442014dbd6434b46"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d08db6245fac41b95e80d31beeb9f5f64f0756daf8e5e4c442014dbd6434b46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d08db6245fac41b95e80d31beeb9f5f64f0756daf8e5e4c442014dbd6434b46"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9cb9478e9a788c9da4dbefecce613292f4510d45992673f530697491b7257d61"
    sha256 cellar: :any,                 x86_64_linux:      "eb31d1bdb85a65c82ca78417ca736e37f778daa94f8cbb669b334fec3e35d5d2"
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
