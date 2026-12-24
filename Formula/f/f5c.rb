class F5c < Formula
  desc "Methylation calling and event alignment for nanopore sequencing data"
  homepage "https://hasindu2008.github.io/f5c/"
  url "https://github.com/hasindu2008/f5c/releases/download/v1.7/f5c-v1.7-release.tar.gz"
  sha256 "043eeb57733a81c6d27b4a4978909d771e496f5c568f6eb43df99200c02e7200"
  license "MIT"

  bottle do
    manifest_sha256 "0dd6f6a0f0ca8e1dc0d243f492349b4ed314b90132bfb48cbacd30020ad71e08"
    sha256 cellar: :any, arm64_golden_gate: "93ff6af319f9f2fa1d70d84a00abb9ea2065b242ef49dde211539c63d0494cac"
    sha256 cellar: :any, arm64_tahoe:       "e26f64c8814cacf3ae1e050b673c6cc1891a3e719f2718ed5b9826b7e3c5c9e0"
    sha256 cellar: :any, arm64_sequoia:     "90f9a676ae714fe284504c45f93ae810c2ead6d64adb4ccfa392d8ce703e300a"
    sha256 cellar: :any, arm64_linux:       "d3c626873dc6579ab90f430edd357b6c182b728b6198e0e9a2219f3446148c1a"
    sha256 cellar: :any, x86_64_linux:      "f946d5b7cf35958ae6ae9fa4caed5f57a54cb09e584bd64484440dc5b7416bd0"
  end

  depends_on "hdf5"
  depends_on "htslib"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--enable-systemhts", *std_configure_args
    system "make", "zstd=1", "CC=#{ENV.cc}", "CXX=#{ENV.cxx}"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    (testpath/"reads.fastq").write <<~EOS
      @read1
      ACGTACGTACGT
      +
      IIIIIIIIIIII
    EOS
    (testpath/"reads.slow5").write <<~EOS
      #slow5_version\t0.2.0
      #num_read_groups\t1
      @run_id\trun0
      #char*\tuint32_t\tdouble\tdouble\tdouble\tdouble\tuint64_t\tint16_t*
      #read_id\tread_group\tdigitisation\toffset\trange\tsampling_rate\tlen_raw_signal\traw_signal
      read1\t0\t8192\t0\t1400\t4000\t5\t10,20,30,40,50
    EOS

    system bin/"f5c", "index", "--slow5", testpath/"reads.slow5", testpath/"reads.fastq"
    assert_path_exists testpath/"reads.slow5.idx"
    assert_match "read1\t12", (testpath/"reads.fastq.index.fai").read
    assert_match version.to_s, shell_output("#{bin}/f5c --version")
  end
end
