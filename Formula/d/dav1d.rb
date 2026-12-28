class Dav1d < Formula
  desc "AV1 decoder targeted to be small and fast"
  homepage "https://code.videolan.org/videolan/dav1d"
  url "https://code.videolan.org/videolan/dav1d/-/archive/1.6.0/dav1d-1.6.0.tar.bz2"
  sha256 "5df52713ac44bb3465aa423ff6000974a783ff09d6b0bff4099488ea30bdc061"
  license "BSD-2-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "97d4dc0ee1d0d730f4a22fb65b878345645eac414f457a737525e3710ec232ad"
    sha256 cellar: :any, arm64_golden_gate: "8b56d7a8b0c87a6191d02a979bca9c05af385e3c74d469ea4c052f5f68303880"
    sha256 cellar: :any, arm64_tahoe:       "c601d38310b57ee7d1c116d3f106ae4df260c9369de91935bf966054fd87f385"
    sha256 cellar: :any, arm64_sequoia:     "124de4128aa6941a5e4b85a0014f09f1653be1ca7a861122a27a6314ef19e902"
    sha256 cellar: :any, arm64_linux:       "c99b189176e1d27839458d26a693d63644e562cb6fb9a3d381810d3f8115ab20"
    sha256 cellar: :any, x86_64_linux:      "5274482b739d247539a426d94402677145ccccaeb28e8e2b0ea163405afef4b7"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  on_intel do
    depends_on "nasm" => :build
  end

  resource "homebrew-00000000.ivf", :test do
    url "https://code.videolan.org/videolan/dav1d-test-data/raw/1.1.0/8-bit/data/00000000.ivf"
    sha256 "52b4351f9bc8a876c8f3c9afc403d9e90f319c1882bfe44667d41c8c6f5486f3"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    testpath.install resource("homebrew-00000000.ivf")
    system bin/"dav1d", "-i", testpath/"00000000.ivf", "-o", testpath/"00000000.md5"

    assert_path_exists (testpath/"00000000.md5")
    assert_match "0b31f7ae90dfa22cefe0f2a1ad97c620", (testpath/"00000000.md5").read
  end
end
