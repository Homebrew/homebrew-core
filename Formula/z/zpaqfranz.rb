class Zpaqfranz < Formula
  desc "Deduplicating command-line archiver and backup tool"
  homepage "https://github.com/fcorbelli/zpaqfranz"
  url "https://github.com/fcorbelli/zpaqfranz/archive/refs/tags/67.1.tar.gz"
  sha256 "abe6d6e2e75adfb8af8e5c1ddd34c3c80f6471eaf49dce800c181c628018fc4e"
  license all_of: [:public_domain, "MIT", "Zlib", "Unlicense", "BSD-2-Clause", "Apache-2.0"]
  head "https://github.com/fcorbelli/zpaqfranz.git", branch: "main"

  # Some versions using a stable tag format are marked as pre-release on GitHub,
  # so it's necessary to check release versions instead of tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1cf63bf137a031571001f52690b4da50dd0ecb5027175f9ada774271cf2fde1f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31eb28323fa00389cfe2de1a8d7033a9b9d9257e4daf242646d03e9c0f02f8fa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9eec14f3d81941f07ed8ae8c5593f46c62b5f597bca87c45900b319b83fb94a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af8fe969f08a7b65702c66e0840799176ccd2b07070eb96a8a61df3f268b3121"
    sha256 cellar: :any,                 arm64_linux:       "68080d937b7b390ae8e5664b6a846ecaa49b0bf4e1c9721622a1b26d413de3f9"
    sha256 cellar: :any,                 x86_64_linux:      "65679b90b2b51d0d15b25a6066a464a32e5f4144e531906ef42a1e9255896285"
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
