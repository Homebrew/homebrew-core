class BwaMem3 < Formula
  desc "Accelerated short-read aligner derived from bwa-mem2"
  homepage "https://github.com/fg-labs/bwa-mem3"
  url "https://github.com/fg-labs/bwa-mem3/releases/download/v0.19.0/Source_code_including_submodules.tar.gz"
  sha256 "a63b3620eee852c70266e6bfe2b2d5f41e176dd5f920142717c1894ccb446e79"
  license "MIT"
  head "https://github.com/fg-labs/bwa-mem3.git", branch: "main"

  depends_on "htslib"
  depends_on "libdeflate"
  depends_on "libsais"
  depends_on "mimalloc"
  depends_on "zlib-ng"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  on_arm do
    depends_on "sse2neon" => :build
  end

  deny_network_access!

  def install
    ENV.runtime_cpu_detection

    # src/hts_output.cpp copies htslib's private hFILE_backend struct, so expose only
    # those internal headers and take the public ones from Homebrew's htslib
    (buildpath/"hts_internal").install "ext/htslib/hfile_internal.h", "ext/htslib/textutils_internal.h"

    # Use Homebrew's htslib, libsais, mimalloc, zlib-ng and sse2neon instead of the bundled submodules
    args = [
      "VERSION_STRING=#{version}",
      "INCLUDES=-Isrc -Ihts_internal",
      "HTS_LIB=#{formula_opt_lib("htslib")}/#{shared_library("libhts")}",
      "LIBSAIS_OBJS=",
      "LIBS_EXTRA=-lsais",
      "MIMALLOC_STAMP=",
      "ZLIBNG_USE_VENDORED=0",
      "ALLOW_UNSUPPORTED_COMPILER=1",
    ]
    args += if OS.mac?
      %W[
        LIBOMP_PREFIX=#{formula_opt_prefix("libomp")}
        LIBDEFLATE_PREFIX=#{formula_opt_prefix("libdeflate")}
        ZLIBNG_PREFIX=#{formula_opt_prefix("zlib-ng")}
        MIMALLOC_LIB=#{formula_opt_lib("mimalloc")}/#{shared_library("libmimalloc")}
        MIMALLOC_LDFLAGS=-lmimalloc
      ]
    else
      ["MIMALLOC_LIB=#{formula_opt_lib("mimalloc")}/libmimalloc.a"]
    end

    system "make", *args
    # On ARM the build leaves `bwa-mem3` as a symlink to `bwa-mem3.arm64`
    bin.install Pathname("bwa-mem3").realpath => "bwa-mem3"
  end

  test do
    (testpath/"ref.fa").write <<~EOS
      >chr1
      ACGTTGCATGCATCGATCGATGCTAGCTAGCTAGCTGATCGATCGTAGCTAGCTAGCATCGATCGATGCATGCA
      TGCATGCTAGCTAGCTAGCATCGATCGATCGATGCTAGCTAGCTAGCTAGCATCGATCGATCGATCGTAGCTAG
    EOS
    (testpath/"reads.fq").write <<~EOS
      @read1
      GCATCGATCGATGCTAGCTAGCTAGCTGATCGATCGTAGC
      +
      IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII
    EOS
    system bin/"bwa-mem3", "index", "ref.fa"
    assert_path_exists testpath/"ref.fa.bwt.2bit.64"
    sam = shell_output("#{bin}/bwa-mem3 mem ref.fa reads.fq")
    assert_match(/^read1\t0\tchr1\t\d+\t\d+\t40M\t/, sam)
  end
end
