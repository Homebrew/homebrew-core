class Bmake < Formula
  desc "Portable version of NetBSD make(1)"
  homepage "https://www.crufty.net/help/sjg/bmake.html"
  url "https://www.crufty.net/ftp/pub/sjg/bmake-20261212.tar.gz"
  sha256 "a28f0b96120463a00cc6760a9d7b3bda312ba7ef7bf94d745d01ede6e7477bb9"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://www.crufty.net/ftp/pub/sjg/"
    regex(/href=.*?bmake[._-]v?(\d{6,8})\.t/i)
  end

  bottle do
    manifest_sha256 "218fe227aba1c35e28bb9b8aa650fd583b9d29e4ed91068f69c3dc09181ed234"
    sha256 arm64_golden_gate: "357b24ab686bcaa8e8f5815aed6cadda48561bb100b36d155eb9f529606ef2a3"
    sha256 arm64_tahoe:       "fbc82bec41651ea046ec42fd2f96c7ae9f4933481546edc78e6d2229608025d5"
    sha256 arm64_sequoia:     "e9ff251dcee7a85e1179f0b0fdc0f85942b1b9cde7ccc792e79c3ca56007273d"
    sha256 arm64_linux:       "afa336fdae1ca4b7fe29817c5cfc57701cd37c7025d5f37a01117dd72be4df7c"
    sha256 x86_64_linux:      "7135c3e0a7ca25654985230280833d2a367d1c54d92a11e74271fbc0d85375e1"
  end

  uses_from_macos "bc-gh" => :build

  deny_network_access!

  def install
    # -DWITHOUT_PROG_LINK means "don't symlink as bmake-VERSION."
    # shell-ksh test segfaults since macOS 11.
    broken_tests = %w[shell-ksh]
    if OS.linux?
      # The sandbox denies reading "/", which these unit tests and "bmake -r -m /" need
      ENV["MK_AUTO_OBJ"] = "no"
      broken_tests += %w[dir opt-chdir opt-where-am-i varname-dot-curdir varname-dot-path]
    end
    ENV["BROKEN_TESTS"] = broken_tests.join(" ")

    args = ["--prefix=#{prefix}", "-DWITHOUT_PROG_LINK", "--install"]
    system "sh", "boot-strap", *args
  end

  test do
    (testpath/"Makefile").write <<~MAKE
      all: hello

      hello:
      	@echo 'Test successful.'

      clean:
      	rm -rf Makefile
    MAKE
    system bin/"bmake"
    system bin/"bmake", "clean"
  end
end
