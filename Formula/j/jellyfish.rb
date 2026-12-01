class Jellyfish < Formula
  desc "Fast, memory-efficient counting of DNA k-mers"
  homepage "https://github.com/gmarcais/Jellyfish"
  url "https://github.com/gmarcais/Jellyfish/releases/download/v2.3.1/jellyfish-2.3.1.tar.gz"
  sha256 "ee032b57257948ca0f0610883099267572c91a635eecbd88ae5d8974c2430fcd"
  license any_of: ["BSD-3-Clause", "GPL-3.0-or-later"]
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "f2a14ad86939f2e1cc75102d4f595ba1b9aa0ed1a7147a7677478f13acd36095"
    sha256 cellar: :any, arm64_golden_gate: "dfe823fa2cc10da62a36ca09e598cf5cd22de6f7c221dc8bd382faae71f23e2f"
    sha256 cellar: :any, arm64_tahoe:       "b240cdd8a3588dd06468982b47868f4e4c7335ac1db0d4d69f6e6aa460e1bc26"
    sha256 cellar: :any, arm64_sequoia:     "1f85b303f6e100db60237fca36d6562832f9803ad2919bcd6ed644298dc09495"
    sha256 cellar: :any, arm64_linux:       "57ddabcfc24c2ad4a2c3c9daa8c2e6db130ee36a825de4fdcdb73ef7f3c6885d"
    sha256 cellar: :any, x86_64_linux:      "16ecbf4be3261d09c0090df5683b07f4bca5bada3e07b2986dac04ed51a38619"
  end

  depends_on "pkgconf" => :build
  depends_on "htslib"

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-big_sur.diff"
  end

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.fa").write <<~EOS
      >Homebrew
      AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC
    EOS
    system bin/"jellyfish", "count", "-m17", "-s100M", "-t2", "-C", "test.fa"
    assert_match "1 54", shell_output("#{bin}/jellyfish histo mer_counts.jf")
    assert_match(/Unique:\s+54/, shell_output("#{bin}/jellyfish stats mer_counts.jf"))
  end
end
