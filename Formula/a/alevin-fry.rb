class AlevinFry < Formula
  desc "Efficient and flexible tool for processing single-cell sequencing data"
  homepage "https://github.com/COMBINE-lab/alevin-fry"
  url "https://github.com/COMBINE-lab/alevin-fry/archive/refs/tags/v0.21.1.tar.gz"
  sha256 "3d525126322837d8e26ff377521e4eccc146fb441e9e847f516caddbf47a138f"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "82b6c5823fcd6c491e1b66afc6498deac5b14758257841f90fcf477fb0202871"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caa8908decaa0ed0be10694f65987e626378866fa2329fa9fb4e616e1cedc2db"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "532227f34eefefceebc50b9e1efee1872134effe6a78ab673d7991f9db513687"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d26c5a9e40b46cd14571d1ed574e2e27d0e55557b91c4b8b45ca6b4876a9a63b"
    sha256 cellar: :any,                 arm64_linux:       "70f95f9b03a71087d0bd9ec29cef3a22f405ca03d01a54a19cf89505fb5c2cda"
    sha256 cellar: :any,                 x86_64_linux:      "452986d7ba38afa23c9c4cb174a9580dc61190fc66a49c02bde4328c04122ec7"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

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
