class Libnsgif < Formula
  desc "Decoding library for the GIF image file format"
  homepage "https://www.netsurf-browser.org/projects/libnsgif/"
  url "https://download.netsurf-browser.org/libs/releases/libnsgif-1.0.1-src.tar.gz"
  sha256 "7a6a8451e2b48a13fce2d11c074821808f75f62cd1a99b0fb7cd7394966725e3"
  license "MIT"
  compatibility_version 1
  head "git://git.netsurf-browser.org/libnsgif.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libnsgif[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "f98265934abfb71895fc6b383dd6d37efad7ba60491b58bf5680685a50a88f34"
    sha256 cellar: :any, arm64_golden_gate: "561e68b4b28c0fbf97c892ee544d4443fb8971156577347ac5911b2504fc89c9"
    sha256 cellar: :any, arm64_tahoe:       "a0a4b1a38be49e8acac7194ddb49ad66325042ceda098fee5067d024fb0f4a4a"
    sha256 cellar: :any, arm64_sequoia:     "c6b4fd77a477d7ad40eba019f0a8bb16e15d2fb503f81c31632b868cf0bf7f66"
    sha256 cellar: :any, arm64_linux:       "05feb72429b183df5e2a6d1ab8b5c9a402970df732a08b1f7df2ba70930bf78b"
    sha256 cellar: :any, x86_64_linux:      "3a7ecee0ebdabd3a1bf75914f6a7bac4fd19f2176e5b77dd6bb9017f74183517"
  end

  depends_on "netsurf-buildsystem" => :build

  deny_network_access!

  def install
    args = %W[
      NSSHARED=#{Formula["netsurf-buildsystem"].opt_pkgshare}
      PREFIX=#{prefix}
    ]

    system "make", "install", "COMPONENT_TYPE=lib-shared", *args
    system "make", "install", "COMPONENT_TYPE=lib-static", *args

    # Adjust and keep a copy of tests for test block
    inreplace "test/nsgif.c", "\"../include/nsgif.h\"", "<nsgif.h>"
    pkgshare.install "test"
  end

  test do
    args = %W[
      -I#{include}
      -L#{lib}
      -lnsgif
      -o test_nsgif
    ]

    system ENV.cc, pkgshare/"test/nsgif.c", *args
    cd pkgshare do
      output = shell_output("test/runtest.sh #{testpath}")
      assert_match "Fail:0 Error:0", output
    end
  end
end
