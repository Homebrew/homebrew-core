class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.1.tar.gz"
  sha256 "d6f36757c5ba488e94b0af50e45b118da5e2834216e23ed5c2a641863f3d62ae"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "88a7ed8038a0d308caab1d78f66be24baf7e0dc7fb78c262cfbcf17b874701d8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d3f76268fd26c81d62b55edb33ed511d99a0b3367aad676478b0d570ff533471"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f274c70a9e6dfd05ad4af8891e9697af44a4f4544589bda73fbd8e8c93fdece5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "817b89e53af9f32457a1950f852ef8db72b8e1c731b32eedf66b677ca355b6f3"
    sha256 cellar: :any,                 arm64_linux:       "5d17a56df8180ced5c93827f21e1942358173d876f968f7487de50276f5b2a84"
    sha256 cellar: :any,                 x86_64_linux:      "13a0478ba51bf77c45a87661a67d142143446ba74c4d625ec1c58c4e9470e08a"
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
