class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.6.tar.gz"
  sha256 "51a13ddd6f612ef45f2d6e56d5bf53d676cf1a2c3a790712da0217e9b13dec10"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5042f8215c23af1e5fd4896249580426893699237f6cf0548ed9cff38da56a8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "285f6fd59e3bff88317b887587d3b26b4dd60fd0fc88c8f67d9feac33d5c8dba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e318520e4cf556934b99a27633c556a8880cc947916b7239a5f36ccd45925c9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0bbb519de239143a70494aa7d697a9dba084fbb5c87b357ee010dd2ebf0ef8bc"
    sha256 cellar: :any,                 arm64_linux:       "c4ca14708e2df460d0e759ab436e1ba114499902e3576bff2b6741b8b016bbf3"
    sha256 cellar: :any,                 x86_64_linux:      "0ed20d0fbdcbab082408ad7627d1a4ffd09ce58232d2d906f8e962e20a71ed03"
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
