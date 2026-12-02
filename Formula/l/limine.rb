class Limine < Formula
  desc "Modern, secure, portable, multiprotocol bootloader and boot manager"
  homepage "https://github.com/Limine-Bootloader/Limine"
  url "https://github.com/Limine-Bootloader/Limine/releases/download/v12.11.3/limine-12.11.3.tar.gz"
  sha256 "cd64a0987cb6ee91a9f66bc0d3ebd207d08e53e5cf1c6bf9e72bcfbb0033ab97"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "817616c8d3df927a091a74f848b7b388e1bdb65919b42d010e6a59580a26b592"
    sha256 arm64_golden_gate: "f5f97f4d8b6b9f8790af427608ef53f43697154e95ec3963f87dcbcad7483ef7"
    sha256 arm64_tahoe:       "7bad507dd69d2ab8a94c85ead9f45310f53c3166c8080fa548a222b248e64820"
    sha256 arm64_sequoia:     "7afe78d66ce0ddced7ee5fedcf2ccb56c497fd186ded2d618868efe36028b8bb"
    sha256 arm64_linux:       "2b69a0d59b66052d8ba7e3db2f3af9e77970eff402824ea1ce75d481a6a3a17e"
    sha256 x86_64_linux:      "c5b5df0ad85af42e50c1066656b3254484f8f0bf0c127a1560bb5bdbcdbcbd26"
  end

  # The reason to have LLVM and LLD as dependencies here is because building the
  # bootloader is essentially decoupled from building any other normal host program;
  # the compiler, LLVM tools, and linker are used similarly as any other generator
  # creating any other non-program/library data file would be.
  # Adding LLVM and LLD ensures they are present and that they are at their most
  # updated version (unlike the host macOS LLVM which usually is not).
  depends_on "lld" => :build
  depends_on "llvm" => :build
  depends_on "mtools" => :build
  depends_on "nasm" => :build

  deny_network_access!

  def install
    # Homebrew LLVM is not in path by default. Get the path to it, and override the
    # build system's defaults for the target tools.
    llvm_bins = formula_opt_bin("llvm")

    system "./configure", *std_configure_args, "--enable-all",
           "TOOLCHAIN_FOR_TARGET=#{llvm_bins}/llvm-",
           "CC_FOR_TARGET=#{llvm_bins}/clang",
           "LD_FOR_TARGET=ld.lld"
    system "make"
    system "make", "install"
  end

  test do
    bytes = 8 * 1024 * 1024 # 8M in bytes
    (testpath/"test.img").write("\0" * bytes)
    output = shell_output("#{bin}/limine bios-install #{testpath}/test.img 2>&1", 1)
    assert_match "error: Could not determine if the device has a valid partition table.", output
  end
end
