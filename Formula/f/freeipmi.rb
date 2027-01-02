class Freeipmi < Formula
  desc "In-band and out-of-band IPMI (v1.5/2.0) software"
  homepage "https://www.gnu.org/software/freeipmi/"
  url "https://ftpmirror.gnu.org/freeipmi/freeipmi-1.7.1.tar.gz"
  mirror "https://ftp.gnu.org/gnu/freeipmi/freeipmi-1.7.1.tar.gz"
  sha256 "638da0b2f2c0f4332e2e47bcfb5662609b5a1a1e59891891e906feded05c4535"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "c4ff92c442762c8fb3f832888dd35ac88cff63909e066d3a650d8557e26e7a37"
    sha256 arm64_golden_gate: "80c1134058a6edeb738d537976b71f92342e383e13abc7cd2426759c32ae8cff"
    sha256 arm64_tahoe:       "c2e2819ec8511989f7bd1663c1ab499e58f911bbd6459af7c4f4d73a9acdc2c9"
    sha256 arm64_sequoia:     "bde38fb78c15d7827a2cd976a98284e23ae95d58476494f5c44d7416291b9218"
    sha256 arm64_linux:       "2d7a0f22cfd7c89268d485800aec5c4bcb11631ec0c64987129733fbb445e165"
    sha256 x86_64_linux:      "25185884a0d771ce3bc79927bfa3672406708aa12556355a09442b322b523305"
  end

  depends_on "texinfo" => :build
  depends_on "libgcrypt"

  on_macos do
    depends_on "argp-standalone"
  end

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-big_sur.diff"
  end

  deny_network_access!

  def install
    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    # Hardcode CPP_FOR_BUILD to work around cpp shim issue:
    # https://github.com/Homebrew/brew/issues/5153
    inreplace "man/Makefile.in", "$(CPP_FOR_BUILD)", "#{ENV.cxx} -E"

    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    system sbin/"ipmi-fru", "--version"
  end
end
