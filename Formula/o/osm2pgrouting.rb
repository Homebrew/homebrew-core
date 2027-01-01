class Osm2pgrouting < Formula
  desc "Import OSM data into pgRouting database"
  homepage "https://pgrouting.org/docs/tools/osm2pgrouting.html"
  url "https://github.com/pgRouting/osm2pgrouting/archive/refs/tags/v3.0.1.tar.gz"
  sha256 "cb65b8f917efb91033e9121414d962527ec5cb2eafc2a6d18a9aee221f7362f6"
  license "GPL-2.0-or-later"
  revision 1
  head "https://github.com/pgRouting/osm2pgrouting.git", branch: "develop"

  bottle do
    manifest_sha256 "68f9c9aeae86e6fd418344cf242a59aab69ef420ecf44ea069b210db878989f7"
    sha256 cellar: :any, arm64_golden_gate: "122288737648f92984ae19e158448ac1eb17e5e6075d198c8e14696b30fd6385"
    sha256 cellar: :any, arm64_tahoe:       "c1ecf2d350275e48154864cc2743fa60e6855e6ed2b6eecf7d50e3d43690cdbc"
    sha256 cellar: :any, arm64_sequoia:     "4af67645ed5bad410526a975162d79e40efd52c62781403e14d718910c66c5c7"
    sha256 cellar: :any, arm64_linux:       "56240ddf56392ec7d3f198a130ddd7963a29be0de1ab0daa0457bd27c1abf1df"
    sha256 cellar: :any, x86_64_linux:      "bbbf283610e5dabdad5d0a584ce98dfbb9525f2f0c55060b91fda381e5e67b1f"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "libpq"
  depends_on "libpqxx"
  depends_on "pgrouting"
  depends_on "postgis"

  uses_from_macos "expat", since: :sequoia

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"osm2pgrouting", "--help"
  end
end
