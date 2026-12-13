class Wandio < Formula
  desc "Transparently read from and write to zip, bzip2, lzma or zstd archives"
  homepage "https://github.com/LibtraceTeam/wandio"
  url "https://github.com/LibtraceTeam/wandio/archive/refs/tags/4.2.8-1.tar.gz"
  version "4.2.8"
  sha256 "ea94564f706e2b7cbab0cc6b57eb62f7c7468c7889f846b32e9ddc56b3a8b4f7"
  license "LGPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[.-]\d+)+)$/i)
    strategy :git do |tags, regex|
      tags.filter_map { |tag| tag[regex, 1]&.gsub(/-1$/, "") }
    end
  end

  bottle do
    manifest_sha256 "8ce0631100d61e302900e5ee5d63d233dd15f84d469eb5745ce6e111570b6af8"
    sha256 cellar: :any, arm64_golden_gate: "de322f6af89a407b9ba29125c5d8b8c617c508e5165b87416c87ea8bc4a83fa0"
    sha256 cellar: :any, arm64_tahoe:       "48b9d780cc102036098d9d9e2f1c499ea3a25ec224f4a927a9905c02a039e1ba"
    sha256 cellar: :any, arm64_sequoia:     "6be5edd8e62ed21ac7882895e41c6e710f2947648f177c1879f9367eb366586c"
    sha256 cellar: :any, arm64_linux:       "a0efb05668e3ca48b3c3f30ff7de3bdb729924c939a3a9150ca57d2de561ca1d"
    sha256 cellar: :any, x86_64_linux:      "06f1b4c0874ab4b81354fb8caf628abd052856edc27d7924577c921f795f1c77"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "lz4"
  depends_on "lzo"
  depends_on "xz" # For LZMA
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./bootstrap.sh"
    system "./configure", "--disable-silent-rules",
                          "--with-http",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"wandiocat", "-z", "9", "-Z", "gzip", "-o", "test.gz",
      test_fixtures("test.png"), test_fixtures("test.pdf")
    assert_path_exists testpath/"test.gz"
  end
end
