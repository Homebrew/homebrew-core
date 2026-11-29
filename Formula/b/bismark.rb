class Bismark < Formula
  desc "Bisulfite read mapper and methylation caller"
  homepage "https://github.com/FelixKrueger/Bismark"
  url "https://github.com/FelixKrueger/Bismark/archive/refs/tags/bismark-rust-v3.5.1.tar.gz"
  sha256 "1411b030b0866bd9ba3082ec25783a5110f54703c47e2e00e558627d4df1eaa4"
  license "GPL-3.0-only"
  head "https://github.com/FelixKrueger/Bismark.git", branch: "master"

  livecheck do
    url :stable
    regex(/^bismark-rust-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0e27de4c7b5e0f4ff5ef515c7dde262723fe641e327afee7961c1209ea36e237"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b2edf9ef4d3e53174417446f9a37273dd8cf1b11a58455e06738b8d6055ecc5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d0959a48de80f9bc21f01df832a9f19a56aaf19e9d2b9aad4726e8809d5f22e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf65cbbb0a8784333c4ca5e053964d03199ca3e94380bb1838716cdb31cb2bb0"
    sha256 cellar: :any,                 arm64_linux:       "6a695fd9c444bf40a011dbf9931ef265fc307288a27f7ead4c119ef04af84721"
    sha256 cellar: :any,                 x86_64_linux:      "e84cf58d1a3ae86a191f6c7b92da2c2a0d4412dccf7e4fa5d835a8b0d1bf0a50"
  end

  depends_on "rust" => :build
  depends_on "bowtie2"
  depends_on "minimap2"

  deny_network_access!

  def fetch
    cd "rust" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rust/bismark")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bismark --version")

    (testpath/"genome/chr.fa").write ">chr\n#{"ACGTACACGTGTACGT" * 40}\n"
    system bin/"bismark_genome_preparation", testpath/"genome"
    assert_path_exists testpath/"genome/Bisulfite_Genome"
  end
end
