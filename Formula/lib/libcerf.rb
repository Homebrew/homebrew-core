class Libcerf < Formula
  desc "Numeric library for complex error functions"
  homepage "https://jugit.fz-juelich.de/mlz/lib/cerf"
  url "https://jugit.fz-juelich.de/mlz/lib/cerf/-/archive/v3.10/cerf-v3.10.tar.bz2"
  sha256 "f9e0576c3daaa88c546595ce01a402b2df4e372264a7032001321e71c3e9ae69"
  license "MIT"
  version_scheme 1
  compatibility_version 1
  head "https://jugit.fz-juelich.de/mlz/lib/cerf.git", branch: "main"

  bottle do
    manifest_sha256 "125558b0ee078fb661d495c3d80cccd955815006eee63e2578fdfcde1c6a8c03"
    sha256 cellar: :any, arm64_golden_gate: "26ff700471fd6cecd19e2e90b4151810eee6ca9ff8f4ee28a353812f8a03e0ca"
    sha256 cellar: :any, arm64_tahoe:       "5de9f712086cf526acabfd397923b29fd810afcd1b34a0d767280d55e3ae7aef"
    sha256 cellar: :any, arm64_sequoia:     "208c380fe6a5f40e59532a8e69e80f9c93acbf7d6b3ff6d53de7463ece048b9a"
    sha256 cellar: :any, arm64_linux:       "bef7c9d8c982c42c4a321f35b23f8515822eb9b37d06bd768a66814b385c1c03"
    sha256 cellar: :any, x86_64_linux:      "e0a7792ebf35bcdde13be838758bc188c0413a87fb58ba90ce8b30e9caea2dc5"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <cerf.h>
      #include <complex.h>
      #include <math.h>
      #include <stdio.h>
      #include <stdlib.h>

      int main (void) {
        double _Complex a = 1.0 - 0.4I;
        a = cerf(a);
        if (fabs(creal(a)-0.910867) > 1.e-6) abort();
        if (fabs(cimag(a)+0.156454) > 1.e-6) abort();
        return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lcerf", "-o", "test"
    system "./test"
  end
end
