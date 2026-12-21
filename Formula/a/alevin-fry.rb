class AlevinFry < Formula
  desc "Efficient and flexible tool for processing single-cell sequencing data"
  homepage "https://github.com/COMBINE-lab/alevin-fry"
  url "https://github.com/COMBINE-lab/alevin-fry/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "7f1f4a6c9b4d8093c2bc6f7c499a75ef67916f4601b76d140cc5eed79830db69"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "dcc34d935d54b22de99ef36540598b0c5ff2600cc2ebd4ea9c787d49a1e30391"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bdd125d9e4fdbdd07da62dd1f4b260dd8bb8c8437ef24cc17c40871e92c5875b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a4aa678a08d76b5832982cafb5206132786eb90c64f9cf2b1b4a01c42bac8fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d730479bd86f3bf944a218f98b043cc7830fa4b8d34f9f1e6c44eda378cf997"
    sha256 cellar: :any,                 arm64_linux:       "abdcd17bc8b75fdc94a302ffb4b78ea1341871c4a1aa8e5a82d70049cc16d621"
    sha256 cellar: :any,                 x86_64_linux:      "eacff331fd05658c864c067597e634d94b09775c05523f41d776cce6eeb21c83"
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
