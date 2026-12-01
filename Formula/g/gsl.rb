class Gsl < Formula
  desc "Numerical library for C and C++"
  homepage "https://www.gnu.org/software/gsl/"
  url "https://ftpmirror.gnu.org/gsl/gsl-2.9.tar.gz"
  mirror "https://ftp.gnu.org/gnu/gsl/gsl-2.9.tar.gz"
  sha256 "9af74cd9f2dde82f36eb9bab12b6c56e408f2f635f56e0b117cb29ba6dd1b31e"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "c8ee7da150ba7aaec66e89034ba015f06b32b0d6e52604af0b718462cf8f77cd"
    sha256 cellar: :any, arm64_golden_gate: "c559bdb14df0cc156ced34423f8cb897d0f3510b843be6e6e9c9c68c5f9381f9"
    sha256 cellar: :any, arm64_tahoe:       "23855a296d1bb1a786e1c832e3ceaa0b3d37f844b6235447b0b7247089fe9cb1"
    sha256 cellar: :any, arm64_sequoia:     "2b8c837651052fe2e3c598234f41f3196174855e22cbf9b748f270204249bb9c"
    sha256 cellar: :any, arm64_linux:       "1fe87b9704807f257b42d78a3116bc663252429c6b6766bbc7e87423599ef0d7"
    sha256 cellar: :any, x86_64_linux:      "8ecaae14e7105cdf9606caf08bc89935c521114922056d4e80f9900b4df98b34"
  end

  deny_network_access!

  def install
    system "./configure", *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make"
    system "make", "install"
  end

  test do
    system bin/"gsl-randist", "0", "20", "cauchy", "30"
  end
end
