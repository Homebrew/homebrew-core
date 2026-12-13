class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.4.tar.gz"
  sha256 "9cf877e143779de0d64f086df76c55526024f832c263d43df6d5ab43b4761b5d"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "23a0486e3a38b5b30223389192ada5a88c0c708a6b59915138624184973fe0e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c92cb92e8ccced14bb322dcce606c55363ee276aa63389e5849a59d662fe9d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "87d4bd3fabceeca8c40a3959fcf73d306bfbd0dd8eb3e81369dfa3c51d77d738"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ad5822d9dbc263a703bdc996ae6c05bf2557332f0ba1c90f0ae718d973672360"
    sha256 cellar: :any,                 arm64_linux:       "dc46509c6a9830669972e512fb32eb686bbb1b1a61c99b9f71dc5ac029956b2d"
    sha256 cellar: :any,                 x86_64_linux:      "3d1875167f1f210fa251f78ecea9892ea09911ec2ede27a3643ecfd94bd16f6f"
  end

  deny_network_access!

  def install
    bin.mkdir

    # JIT only works on Intel (might work on Linux aarch64, but not Apple Silicon)
    ENV.append_to_cflags "-DNOJIT" unless Hardware::CPU.intel?

    system "make", "install", "-f", "NONWINDOWS/Makefile", "PREFIX=#{prefix}"
    man1.install Utils::Gzip.compress("man/zpaqfranz.1")
  end

  test do
    output = shell_output("#{bin}/zpaqfranz autotest")
    assert_match "ERROR 0", output
  end
end
