class Crun < Formula
  desc "Fast and lightweight fully featured OCI runtime and C library"
  homepage "https://github.com/containers/crun"
  url "https://github.com/containers/crun/releases/download/1.32/crun-1.32.tar.zst"
  sha256 "db19d11654d27631f14d8db79c30eea0fda40f2ed166470a3be22b2650dbf7e9"
  license any_of: ["GPL-2.0-or-later", "LGPL-2.1-or-later"]
  compatibility_version 1

  bottle do
    manifest_sha256 "b0dc379c4a470fb190756878635971c86f5b2451bc130db1872936bedd16ee26"
    sha256 cellar: :any, arm64_linux:  "7382d31fb7208516ba5cc956ba54ba1694b781915c2e844ac7df7cd1cdc45670"
    sha256 cellar: :any, x86_64_linux: "f627f95a3646294c2b00895c250b7daa630184c2bd0816f184866ddaed65a766"
  end

  head do
    url "https://github.com/containers/crun.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  depends_on "go-md2man" => :build
  depends_on "pkgconf" => :build
  depends_on "python@3.15" => :build

  depends_on "json-c"
  depends_on "libcap"
  depends_on "libseccomp"
  depends_on :linux
  depends_on "systemd"

  deny_network_access!

  def install
    system "./autogen.sh" if build.head?
    system "./configure", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    assert_empty shell_output("#{bin}/crun --root=#{testpath} list -q").strip
  end
end
