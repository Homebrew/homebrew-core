class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/66.3.tar.gz"
  sha256 "bc20100f2724707aa805fecbbc54e72f5c21e5df8b1d85ad6bd3efc61e80b710"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4f9963518a5b78cd3ff921196d893722042f78b15ac1c940c6d9cb70d9203a53"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "34c574e2fce5895e1d0e340c03e74cc85028cadb78373265fe4c75ae4791ae55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b4e3b02c9e145a95bd97e11df00c56ea2c148ad4fea2c84ed55538761d0e4232"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d2c5deff52320fa2bac120154de6721ab8f5b2c1acf2f60427c9fe81a74ec2ec"
    sha256 cellar: :any,                 arm64_linux:       "3eea8bcb772c890d62c4f868a918a9c86758206f3115deec77088aa57ede8580"
    sha256 cellar: :any,                 x86_64_linux:      "f5436d082d09f2c080ae3972c5964b138e43bc2eb16c0df2ab03dedadfddd5ac"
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
