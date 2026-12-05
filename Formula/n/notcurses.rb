class Notcurses < Formula
  desc "Blingful character graphics/TUI library"
  homepage "https://nick-black.com/dankwiki/index.php/Notcurses"
  url "https://github.com/dankamongmen/notcurses/archive/refs/tags/v3.0.18.tar.gz"
  sha256 "229c6ee7448019c1a4b277df2c47ec0bf3a2ea18bde4f91d96232fc9387a4ea1"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3096a2f3cdb8761dfd5231d1c7e4bd5c218756f2f7ad0aeccb5b805d98ed4f1c"
    sha256 arm64_golden_gate: "381273091edcdb5ca166763c000fc4e05677850df16557f0becebb1d358f20fa"
    sha256 arm64_tahoe:       "f0170e62c030c0fa543ad37a9184a548e556dfee8efbc99446957fce171222a2"
    sha256 arm64_sequoia:     "a60640a1108331c4d2a1dc3c95a1d5473b8491c67266221147596c8794f869b2"
    sha256 arm64_linux:       "84aca83b0de358f9210cfdedad8e66ba3d73cf00ff982f7f867489a72baacc37"
    sha256 x86_64_linux:      "d8b593702ca46a4a15281fea718863b7fe96bc720fdc905768c20db1e97a1a6c"
  end

  depends_on "cmake" => :build
  depends_on "doctest" => :build
  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "libdeflate"
  depends_on "libunistring"
  depends_on "ncurses"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    require "pty"

    # Notcurses rejects dumb terminals; it opens `/dev/tty`, so give it its own PTY to avoid SIGTTOU
    ENV["TERM"] = "dumb"
    output_log = testpath/"output.log"
    PTY.spawn(bin/"notcurses-info", [:out, :err] => output_log.to_s) do |r, _w, pid|
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.wait(pid)
    end
    assert_equal 1, $CHILD_STATUS.exitstatus
    assert_match "required terminfo capability 'cup' not defined", output_log.read
  end
end
