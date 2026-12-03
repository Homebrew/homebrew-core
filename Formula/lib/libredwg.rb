class Libredwg < Formula
  desc "DWG utilities"
  homepage "https://www.gnu.org/software/libredwg/"
  url "https://ftpmirror.gnu.org/libredwg/libredwg-0.15.tar.gz"
  mirror "https://ftp.gnu.org/gnu/libredwg/libredwg-0.15.tar.gz"
  sha256 "5e6ffef2d680079e25029a88058ca8a1ccae735924ce0bc576331107da740fe6"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "30db1d1d9211599dc9d478275b74731610e6306d2139e10af6505787f7d48c7c"
    sha256 cellar: :any, arm64_golden_gate: "5aeddca5b226abc1514ae35d58d152c9c2ffaaac29c516fce2414dfe4b6e4b3f"
    sha256 cellar: :any, arm64_tahoe:       "1f9851ec9c6ca2568d08103a2553384845f2b5b8736844591d14542440cb5293"
    sha256 cellar: :any, arm64_sequoia:     "1bd96cc918ad05f71961a904a31dc7b9a48b80bc77d4270777a70d3e7e2ffd4f"
    sha256 cellar: :any, arm64_linux:       "c5c7578acbe6b171297c1f712a1f14f75e0ca5409627f784265e8d2a58dd094c"
    sha256 cellar: :any, x86_64_linux:      "a2f2aedebac3f625bce765f89cfa3e98e16bfa9365c9f120189a4dced4c3f7c8"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "texinfo" => :build

  resource "testdata", :test do
    url "https://github.com/LibreDWG/libredwg/raw/refs/heads/master/test/test-data/example_2000.dwg"
    sha256 "34574244d7556d1ef7b437443d9b3d1ad8662e1c669c42d80cff6a8a19799be9"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    resource("testdata").stage do
      system bin/"dwgread", "-o", "example_2000.dxf", "example_2000.dwg"
      assert_path_exists "example_2000.dxf"
    end
  end
end
