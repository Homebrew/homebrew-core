class Autocycler < Formula
  desc "Tool for generating consensus long-read assemblies for bacterial genomes"
  homepage "https://github.com/rrwick/Autocycler"
  url "https://github.com/rrwick/Autocycler/archive/refs/tags/v0.8.2.tar.gz"
  sha256 "2c79222c5d6144e5029e8f8619cb4df8c3fced7faa82b455376867080ec0969f"
  license "GPL-3.0-or-later"
  head "https://github.com/rrwick/Autocycler.git", branch: "main"

  bottle do
    manifest_sha256 "49260691a6ae0e6d4fd3c8e5b97b20cbc98328d142adf2251eb27a79fbd269df"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ebab08f0e10df08923e12088090eea7adf9f9e28b74e008d9d6fcfdcf0ea6cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f1ca27a3453cbb9d4596fc0bf00e0aee3bc1fb84d2df61ae6ce0c6d617ccc46"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6b1f3a081c78b07b400639c08a3c65d69e96b7db574456f935cc61788600b4a"
    sha256 cellar: :any,                 arm64_linux:       "3fe4041e06789040e9f6ae64f560491739df1113673b73db32a45b52c5bbe23e"
    sha256 cellar: :any,                 x86_64_linux:      "7f5dbd8714e406dc5d376b6ffbf2d19ebf2982a57a439000329ce6e0afd39070"
  end

  depends_on "rust" => :build

  resource "autocycler-demo-dataset", :test do
    url "https://github.com/rrwick/Autocycler/releases/download/v0.1.0/autocycler-demo-dataset.tar"
    sha256 "70a5480b4390b2629a9406aad788cb2813570827b86b37b982609e6842ba0bc9"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    resource("autocycler-demo-dataset").stage testpath
    system bin/"autocycler", "subsample", "--reads", "reads.fastq.gz",
                             "--out_dir", "subsampled_reads",
                             "--genome_size", "242000"
    assert_path_exists "subsampled_reads"
  end
end
