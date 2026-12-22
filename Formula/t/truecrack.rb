class Truecrack < Formula
  desc "Brute-force password cracker for TrueCrypt"
  homepage "https://github.com/lvaccaro/truecrack"
  url "https://storage.googleapis.com/google-code-archive-downloads/v2/code.google.com/truecrack/truecrack_v35.tar.gz"
  version "3.5"
  sha256 "25bf270fa3bc3591c3d795e5a4b0842f6581f76c0b5d17c0aef260246fe726b3"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 2
    manifest_sha256 "4d6755c9a28dd1a1ffc5775743a2ea2e8dd58b4a633a3175a50606614b30be13"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "261cbef1db395e9213a3ee880f35ba0f48fdd6bc32214ea0445dabe3b954dd19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea28b2360b68781af0a4e94bfe6595cbca50b9a0185a8eedda02ffc465229120"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "294978c5b1b5f24a9603c722477ffd09c334bd246ee93af0ee1cbcc17864c27a"
    sha256 cellar: :any,                 arm64_linux:       "acf10f988b2436b51a5ff008054d7114e4849700de7f8d77839d7c2d99337510"
    sha256 cellar: :any,                 x86_64_linux:      "1958ece1c68cfa8b683680e6ca523855dc6b3ee8ccdf2236d33058b8ffb07a7b"
  end

  # Fix missing return value compilation issue
  patch do
    url "https://gist.githubusercontent.com/anonymous/b912a1ede06eb1e8eb38/raw/1394a8a6bedb7caae8ee034f512f76a99fe55976/truecrack-return-value-fix.patch"
    sha256 "8aa608054f9b822a1fb7294a5087410f347ba632bbd4b46002aada76c289ed77"
    type :unofficial
    resolves "https://github.com/lvaccaro/truecrack/issues/41"
  end

  deny_network_access!

  def install
    if OS.linux?
      # Issue ref: https://github.com/lvaccaro/truecrack/issues/56
      inreplace "src/Makefile.in", /^CFLAGS = /, "\\0-fcommon -Wno-implicit-function-declaration "
    elsif DevelopmentTools.clang_build_version >= 1403
      # Fix compile with newer Clang
      inreplace "src/Makefile.in", /^CFLAGS = /, "\\0-Wno-implicit-function-declaration "
    end

    args = []
    # Help old config scripts identify arm64 linux
    args << "--build=aarch64-unknown-linux-gnu" if OS.linux? && Hardware::CPU.arm64?

    # Re datarootdir override: Dumps two files in top-level share
    # (autogen.sh and cudalt.py) which could cause conflict elsewhere.
    system "./configure", "--enable-cpu",
                          "--datarootdir=#{pkgshare}",
                          "--mandir=#{man}",
                          *args, *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"truecrack"
  end
end
