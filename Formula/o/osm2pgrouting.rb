class Osm2pgrouting < Formula
  desc "Import OSM data into pgRouting database"
  homepage "https://pgrouting.org/docs/tools/osm2pgrouting.html"
  url "https://github.com/pgRouting/osm2pgrouting/archive/refs/tags/v3.0.1.tar.gz"
  sha256 "cb65b8f917efb91033e9121414d962527ec5cb2eafc2a6d18a9aee221f7362f6"
  license "GPL-2.0-or-later"
  revision 1
  head "https://github.com/pgRouting/osm2pgrouting.git", branch: "develop"

  bottle do
    manifest_sha256 "b3b71aeea31eb75899f3dbe1d41c42a1714cd033a1e97c5740f75e1ae5c52297"
    sha256 cellar: :any, arm64_golden_gate: "6ca58b4846a485feda696f83796d46c61284e857ac75f74db926883bf6a7dc6f"
    sha256 cellar: :any, arm64_tahoe:       "607ff9184758d6b8509f264bb5c84423d34fbf5bed5a4fc94763453d5e847109"
    sha256 cellar: :any, arm64_sequoia:     "4a528e48f84db794ff22f9b6183abe4f0fd4417bafaf78d533f70740cb69448f"
    sha256 cellar: :any, arm64_linux:       "feb11fc96a7375ad8ab5ac3d4106c498f139fd7f36aa5259e4162067b159e3ad"
    sha256 cellar: :any, x86_64_linux:      "8655d622afc3deb31a6a3408a23cbaa09477900ec0f05463df18498e7156395b"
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
