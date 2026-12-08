class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.2.tar.gz"
  sha256 "de4b9199ec69de59f374ee094db6b07138a33b1b15fc52850ad98522570220c3"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "59226d20711cfc81fdca807da34c865902cd666145fb967b144de38594e83707"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3c85b4d357fda273b1fe92bd1241d3ddb3b13909f5e0b8ed084f98035621384"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d815297de52d91218f332865da203b9a9f97e03f54228628776feaa99bb1923"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83e329519ddeba901c602e4c41980b4bb4b6207289964a6a4569c7dbd95de17b"
    sha256 cellar: :any,                 arm64_linux:       "6ed1d6f3e09c346eb439944fcfedff119b6bb7012fb05d27739098aef6ffca26"
    sha256 cellar: :any,                 x86_64_linux:      "e978d9272cc2fa6c13a1e410df9f53e7e6018557338a0d27a18f623dc600c463"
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
