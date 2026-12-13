class Breseq < Formula
  desc "Computational pipeline for finding mutations in short-read DNA resequencing data"
  homepage "https://barricklab.org/breseq"
  url "https://github.com/barricklab/breseq/releases/download/v0.40.4/breseq-0.40.4-Source.tar.gz"
  sha256 "d2ad8b49da0695ae8f1e018f5c7096ca87767c861a31f6884a9f3467cbfef5b8"
  license all_of: ["GPL-2.0-or-later", "MIT", "BSD-3-Clause"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "360dd66ad142838230c0804c0791a2dacfd8363b0ccff74993c7f8c0ef507951"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27f7d75905bb4058d4893b8855358352fc8b560aca25030f15af55f6742b25b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "628a9d0251758ecf0cf1e87b665800a863e7a29b6a7124e5cef314c8231f992e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cb4ae72dba49bacbd58324b4ba00a5ccaf80434d5919efb46f4bb63290bfb37"
    sha256 cellar: :any,                 arm64_linux:       "f4f90c2f5630b558594d33c42f2a76bfb823cc52e361041eb0e84d6a694b47c8"
    sha256 cellar: :any,                 x86_64_linux:      "7a0cff41b39ebd6d24bc9abca74c492b4e9a62b11699ebba3bec82f6d18888be"
  end

  head do
    url "https://github.com/barricklab/breseq.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "bowtie2"
  depends_on "r"

  on_linux do
    depends_on "zlib-ng-compat"

    # Backport of https://github.com/samtools/htslib/commit/515f6df8ff7dab6c80d0e7aede6e60826ef5374
    # Currently not possible to easily unbundle htslib: https://github.com/barricklab/breseq/issues/399
    patch do
      file "Patches/breseq/zlib-ng.patch"
    end
  end

  resource "homebrew-test-gbk", :test do
    url "https://raw.githubusercontent.com/barricklab/breseq/refs/tags/v0.39.0/tests/data/REL606/REL606.fragment.gbk"
    sha256 "0e6edf3df46da73db9d07622316e0b9617e7a95faf87589bb0a7bc2393e2d92e"
  end

  resource "homebrew-test-fastq", :test do
    url "https://raw.githubusercontent.com/barricklab/breseq/refs/tags/v0.39.0/tests/data/REL606/REL606.fragment.2.fastq"
    sha256 "79775ab79421d43b41087f256f99f38681af5421d1303b86e6e92a471edbb0fb"
  end

  deny_network_access!

  def install
    system "./bootstrap.sh" if build.head?
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    testpath.install resource("homebrew-test-gbk")
    testpath.install resource("homebrew-test-fastq")

    assert_match version.to_s, shell_output("#{bin}/breseq --version")
    system bin/"breseq", "-r", "REL606.fragment.gbk", "REL606.fragment.2.fastq"
    assert_path_exists "output"
  end
end
