class FastqTools < Formula
  desc "Small utilities for working with fastq sequence files"
  homepage "https://github.com/dcjones/fastq-tools"
  url "https://github.com/dcjones/fastq-tools/archive/refs/tags/v0.8.3.tar.gz"
  sha256 "0cd7436e81129090e707f69695682df80623b06448d95df483e572c61ddf538e"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "0271e8840a8454892422d3a3e999f147228b850e6a188da417accd696191ccea"
    sha256 cellar: :any, arm64_golden_gate: "24776b7f0614c8f9ad91b25c8ca825a46c736bf19ebeef2b680f6cc92a762cc9"
    sha256 cellar: :any, arm64_tahoe:       "cfdae5b71e10d04a6d2e0907a1178cf88ec0cbb50ef130b35bc4fe1681b5e89f"
    sha256 cellar: :any, arm64_sequoia:     "5f599b722319fe01cf1e0c1f1868c3b4c92a47ce20d1f3a3132bf091611b701c"
    sha256 cellar: :any, arm64_linux:       "da44906748091fa0425a83233d79d61b77e69aaa0351cafa46fb93a102a2766a"
    sha256 cellar: :any, x86_64_linux:      "113110c42521f3f21d90d1f5bfa230227106f46ad0d7a8bb3e5aad53822add7e"
  end

  # Last release on 2020-10-30 and needs EOL `pcre`
  deprecate! date: "2026-01-12", because: :unmaintained
  disable! date: "2027-01-12", because: :unmaintained

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pcre"

  deny_network_access!

  def install
    system "./autogen.sh"

    # Fix compile with newer Clang
    # upstream bug report, https://github.com/dcjones/fastq-tools/issues/32
    if DevelopmentTools.clang_build_version >= 1403
      inreplace "configure" do |s|
        s.sub! "-Wall", "-Wall -Wno-implicit-function-declaration"
      end
    end

    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.fq").write <<~EOS
      @U00096.2:1-70
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
      +
      IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII0000000000
    EOS

    assert_match "A\t20", shell_output("#{bin}/fastq-kmers test.fq")
    assert_match "1 copies", shell_output("#{bin}/fastq-uniq test.fq")
  end
end
