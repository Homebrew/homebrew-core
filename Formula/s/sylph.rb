class Sylph < Formula
  desc "Ultrafast taxonomic profiling and genome querying for metagenomic samples"
  homepage "https://github.com/bluenote-1577/sylph"
  url "https://github.com/bluenote-1577/sylph/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "41216e57324f299910b0ed2999960f80ca4016d33a0c7b3be4c57069dd31715e"
  license "MIT"

  bottle do
    manifest_sha256 "57ee4074e4e02e3c7b6d4066939d2097be4141ded27dabc876d2948cb1a2d7f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef66d364a7cac14533307288286aa1cab09d827ae23cfe20a7b8e7779fa6cb7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfae85f0877628ca38706e6abf2748d36cb260d3924e1cbf2c36e2ccb29e6a97"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f6224d7f424be70986164e227b301aa8df1d7a246d6e2767bd64e0177e37f074"
    sha256 cellar: :any,                 arm64_linux:       "0b83f2559d4e2235501508bfd080872045b861828b8fa583f2f78bccb6c34487"
    sha256 cellar: :any,                 x86_64_linux:      "d7526daea620e23aeee5f968cb5f31da20513650ddca9a3756bf3f9af90edb69"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    pkgshare.install "test_files"
  end

  test do
    cp_r pkgshare/"test_files/.", testpath
    system bin/"sylph", "sketch", "o157_reads.fastq.gz"
    assert_path_exists "o157_reads.fastq.gz.sylsp"
  end
end
