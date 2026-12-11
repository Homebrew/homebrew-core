class Baresip < Formula
  desc "Modular SIP useragent"
  homepage "https://github.com/baresip/baresip"
  url "https://github.com/baresip/baresip/archive/refs/tags/v4.14.0.tar.gz"
  sha256 "1aa4d65fdd86eb9e58a710b919884d26a89e5bc6e765a6115f547ab9379451de"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "510444b2331674666ab5ee8153162ed398ed633ca25817499380c8e898b39eb4"
    sha256 arm64_golden_gate: "b7261297fcb769f2e341986fa00dc6eb47bb1568ccce3b77dea04e8354701433"
    sha256 arm64_tahoe:       "bf46bb0088fd082d344bfc2fc34962873a060078e1a1ed00456c79cd8ae59336"
    sha256 arm64_sequoia:     "def1b4afa5170a078f4c3f1fff6199630e62b1bb44f7c53cf3637eeb800da228"
    sha256 arm64_linux:       "c903662f2d0d543c7d369197017a7a9416c0a745e4372c4520e99101026570f3"
    sha256 x86_64_linux:      "98234e1398ad644792c1ce67dbe3ebdbcc914aab65c5a618c8bccdd0ad7f3ff5"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libre"

  allow_network_access! :test

  def install
    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DRE_INCLUDE_DIR=#{formula_opt_include("libre")}/re
    ]
    args += %w[EXE SHARED].map { |type| "-DCMAKE_#{type}_LINKER_FLAGS=-Wl,-dead_strip_dylibs" } if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"baresip", "-f", testpath/".baresip", "-t", "5"
  end
end
