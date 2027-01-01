class Micropython < Formula
  desc "Python implementation for microcontrollers and constrained systems"
  homepage "https://www.micropython.org/"
  url "https://github.com/micropython/micropython/releases/download/v1.30.0/micropython-1.30.0.tar.xz"
  sha256 "5f84c305971effb112b0588818d3d99bcbbce3f20179ba85f481e50672ae8ff4"
  license "MIT"

  bottle do
    manifest_sha256 "f5c1473852d291f4ded7af08b643db4205d9ad7a59dd8c23d527733b2f37e893"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10bf5d89fb27d7e5690b0a43052ac6107bca0c3ca44ef74143ab220c1d6acea8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b84da9d322ea32e18ed2162a6112d41f9230a33f9945abf99e317d84a288c4dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "85753cf2ed5029f0daf04b7163797b41bc0161309bc58805c4712ca4f00fdd07"
    sha256 cellar: :any,                 arm64_linux:       "3dcf6416e309e815aa14d02a67bbc107de2cebc0f7bad848b92b58554f59b71c"
    sha256 cellar: :any,                 x86_64_linux:      "33c7f0126afc2672b5b475d67af7f0c1c6f02968ab73687cea30481428a0b6d4"
  end

  depends_on "pkgconf" => :build
  uses_from_macos "libffi"
  uses_from_macos "python" # Requires libffi v3 closure API

  deny_network_access!

  def install
    system "make", "-C", "ports/unix", "install", "PREFIX=#{prefix}"
    bin.install "mpy-cross/build/mpy-cross"
  end

  test do
    lib_version = "6" if OS.linux?

    # Test the FFI module
    (testpath/"ffi-hello.py").write <<~PYTHON
      import ffi

      libc = ffi.open("#{shared_library("libc", lib_version)}")
      printf = libc.func("v", "printf", "s")
      printf("Hello!\\n")
    PYTHON

    system bin/"mpy-cross", "ffi-hello.py"
    system bin/"micropython", "ffi-hello.py"
  end
end
