class F5c < Formula
  desc "Methylation calling and event alignment for nanopore sequencing data"
  homepage "https://hasindu2008.github.io/f5c/"
  url "https://github.com/hasindu2008/f5c/releases/download/v1.7/f5c-v1.7-release.tar.gz"
  sha256 "043eeb57733a81c6d27b4a4978909d771e496f5c568f6eb43df99200c02e7200"
  license "MIT"

  depends_on "hdf5"
  depends_on "htslib"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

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
