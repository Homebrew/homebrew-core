class Havn < Formula
  desc "Fast configurable port scanner with reasonable defaults"
  homepage "https://github.com/mrjackwills/havn"
  url "https://github.com/mrjackwills/havn/archive/refs/tags/v0.3.11.tar.gz"
  sha256 "52c0926c7287d628ac59337458fb47a7ed16165edb736ad97a72d39d7856a08e"
  license "MIT"

  bottle do
    manifest_sha256 "0de74eeefcbae5e3c8a610be700e72cd92a7729491ac247724d123d2d1315dbc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b84fbe76a75832594d201b2cbb0217784c0318b6d08e5a217cbbd0b61242560d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60a944a53c6e556d2bac2d4d0b51e6fe39ebc4778a880298e22f8ee55ee83559"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cca5b75cca61346a9195bc044578d8075fcd013c03ee1c404f498ca802c3c934"
    sha256 cellar: :any,                 arm64_linux:       "a532674e1575991fe7a34ff8a13d910152a2baf2a8026c3eee31886483f133af"
    sha256 cellar: :any,                 x86_64_linux:      "84a42f1179ab2babbcf7cf6187b2dbd20b19ba5a4252a83eb1a26e66649fc7e8"
  end

  depends_on "rust" => :build

  # `test do` block connects to example.com.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/havn example.com -p 443 -r 6")
    assert_match "1 open\e[0m, \e[31m0 closed", output

    assert_match version.to_s, shell_output("#{bin}/havn --version")
  end
end
