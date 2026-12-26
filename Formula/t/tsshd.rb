class Tsshd < Formula
  desc "UDP-based SSH server with roaming support"
  homepage "https://trzsz.github.io/tsshd"
  url "https://github.com/trzsz/tsshd/archive/refs/tags/v0.1.12.tar.gz"
  sha256 "4d5d915a9ce834d0beff677e54b40a25a5743394f63567ee13fbe165d44a6383"
  license "MIT"

  bottle do
    manifest_sha256 "88c02ba04095522868005990b30031c9e97e871086da97ddd5c3a6aa6eb67a22"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "96102b02b8d1adc612d75854c2078446c2ca019a38de26722d261c1ad50cacfd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "96102b02b8d1adc612d75854c2078446c2ca019a38de26722d261c1ad50cacfd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "96102b02b8d1adc612d75854c2078446c2ca019a38de26722d261c1ad50cacfd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cdf0684c1c265a67f6b29a05c24e37f3084b60f4f3e675317bf3baff6cf6cc8c"
    sha256 cellar: :any,                 x86_64_linux:      "6f208a697ebefc67128f3cc43fa07eac647194a97c4c4f9cfe1706dc3af9e1ff"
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
