class AlevinFry < Formula
  desc "Efficient and flexible tool for processing single-cell sequencing data"
  homepage "https://github.com/COMBINE-lab/alevin-fry"
  url "https://github.com/COMBINE-lab/alevin-fry/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "71ff89b2fef2e5bf4d4df5d1252f96b360473eabfe05732b45157d7a0aa8c7d9"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "9f5f8bf5e89cf53db491b9f5c9f4eabc311bd85875449c7e41c2b980aaa96aea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76e152193022f0983c365c1a85fffabd36c9687d2c4eb0c78b787645c9ed6d41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e76d0d6b666e13725c4cf66e438bc29316654241fca6ae52155519ee94241b63"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0962f841aa8f8d5e65efc1f2774b5f2a1b432a6f60e28440961dd840052bcb5"
    sha256 cellar: :any,                 arm64_linux:       "ab3790743342495355552092801f193fb26ff5e40d3c330948f5bb28004e7d3a"
    sha256 cellar: :any,                 x86_64_linux:      "d5dd8cfbf6971579cdf5979c2378ea828ef5bfa4a749423a25eade88403f0332"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/alevin-fry --version")

    sam = testpath/"test.sam"
    sam.write <<~EOS
      @SQ\tSN:chr1\tLN:500
      r1\t0\tchr1\t100\t0\t4M\t*\t0\t0\tATGC\t*\tCR:Z:ATGC\tUR:Z:ATGC
    EOS
    system bin/"alevin-fry", "convert", "--bam", "test.sam", "--output", "test.rad"
    assert_path_exists "test.rad"
  end
end
