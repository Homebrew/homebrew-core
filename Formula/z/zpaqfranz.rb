class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.5.tar.gz"
  sha256 "1385da8e46193fea697b77c02259517389237c5a4c3336821f095675a20b85ae"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "eadb8a171c12ede0ca7ddda31835637532a11de3a48fe255340654d189900a62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f07996919d48d4e9e4562cf50f72ba136664bc1fa57ff1e4acd26b3ec8181fe9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "186e12ff275ca57e463d71422d4915ba9ba1df3f2eacccba1a3a7a1d83adf1fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78a40b6ed45e26abbaae7480b8b92196b4c8d2428e2b7c0bf5eeda69692cc971"
    sha256 cellar: :any,                 arm64_linux:       "f56336295d6f4affeb0885a47a9e9160a187d5d705cf8ce7324761a42e7a5978"
    sha256 cellar: :any,                 x86_64_linux:      "9ca38d205ca45357a1e73b11e04954b92eaa070a491c2930ed11db1f8deea90b"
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
