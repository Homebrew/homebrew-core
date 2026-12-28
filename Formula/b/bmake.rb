class Bmake < Formula
  desc "Portable version of NetBSD make(1)"
  homepage "https://www.crufty.net/help/sjg/bmake.html"
  url "https://www.crufty.net/ftp/pub/sjg/bmake-20261221.tar.gz"
  sha256 "3301026c2f53ae5546d2fb6eb1edc01237c6513d30aaa61e3ba263a65ca665da"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://www.crufty.net/ftp/pub/sjg/"
    regex(/href=.*?bmake[._-]v?(\d{6,8})\.t/i)
  end

  bottle do
    manifest_sha256 "4015c0af75495e2b33c9fe3ec8736e35cd311a27923837701c5931ad177687e3"
    sha256 arm64_golden_gate: "21454089a0c5a3680bcb60fff6a3970e202f190eee06037a511569aa8b24fc06"
    sha256 arm64_tahoe:       "f362377c563186b7180d89e2789a372c7b6f8afe4b7d3dd1d718ab9982e0308e"
    sha256 arm64_sequoia:     "a8d09555e35897513e3d37eb610dd5222ce51e16e45c82df31b927f64ea57781"
    sha256 arm64_linux:       "3f91226c49f410ccc91c1bc6969cf9df226217786d3fc175fcbd23856bd3200c"
    sha256 x86_64_linux:      "862189d505ef490a61441d724da78176ec15c65b8bd45fb2b91733bc53f7a277"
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
