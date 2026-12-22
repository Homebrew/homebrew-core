class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.7.tar.gz"
  sha256 "490ae731c04cc1008925a72488e1a5f62457d0829afda2c47c0b412f66ebfdf4"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "06195405ceaf936786a63b9912c288516eeded8fac4a7d78eb61b8e12525527b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5396735deef0cb5311553f4c8047cae5fb83ef651a7847e2646b9cdc7b4d077c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "986c0f0a089437a98ef9b44717491169eb4a8b61b8fc696c62c0b00c0cfb3134"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f89437de46f8b2961d3cc7fd7bb5616693f26a36a0da3b6ed75951b2dba0d278"
    sha256 cellar: :any,                 arm64_linux:       "1be18a3434814d163c8b4a612cd7a7fd92589cef8f99c217f40bc31584359a70"
    sha256 cellar: :any,                 x86_64_linux:      "a1998e0ededa6f0fbb338f3f6dcc937c834af43c3b0dfcee0eb292884747fbd5"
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
