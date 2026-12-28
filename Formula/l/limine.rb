class Limine < Formula
  desc "Modern, secure, portable, multiprotocol bootloader and boot manager"
  homepage "https://github.com/Limine-Bootloader/Limine"
  url "https://github.com/Limine-Bootloader/Limine/releases/download/v12.12.0/limine-12.12.0.tar.gz"
  sha256 "8c231fc8de9b7e89fce9ba0b9876af0d0000b82b4183662676e4c6189ea6aa23"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "bad3c3e771a189a5b6e0f0fc03181210c11022ee894f983e0b05335e37584f7a"
    sha256 arm64_golden_gate: "33164afb998239bf50704c3cc98725901bd6898d0fecd65af697543eeb9f0a3e"
    sha256 arm64_tahoe:       "db656839f17890b1d87ec5ccb0e34057d251e178b0f24b0b6b3cc71985b2b3d6"
    sha256 arm64_sequoia:     "5e9c0af74afe969cd6532946a01a9875b92c5f1cfd6c9a67bbaeda00d869ef2d"
    sha256 arm64_linux:       "d9ded6695d89779075f91313be75f34cfcb5085b84bfbef0362ff433248c5312"
    sha256 x86_64_linux:      "5fb6e7d89cd940e8086039f4aec9f9d3111db9ddd935fcc76b8fc3ddc006bdbc"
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
