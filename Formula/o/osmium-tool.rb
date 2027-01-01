class OsmiumTool < Formula
  desc "Libosmium-based command-line tool for processing OpenStreetMap data"
  homepage "https://osmcode.org/osmium-tool/"
  url "https://github.com/osmcode/osmium-tool/archive/refs/tags/v1.19.1.tar.gz"
  sha256 "e629d2f3e500ffa5df6f1b1689161ab3dea3a82f66beec2b453a74b8d782f949"
  license "GPL-3.0-or-later"
  revision 2
  compatibility_version 1

  bottle do
    manifest_sha256 "160b02492271ce8d2b888c754ad66ef00e2f924ad839735099eace8c8b93e2da"
    sha256 cellar: :any, arm64_golden_gate: "4cfd072b03d403ffd3679db33a0524a6d9c4caeed2d02b32a70a4328e094c9d5"
    sha256 cellar: :any, arm64_tahoe:       "7223791858decab99eddc385ba59d7cbbb32c5a48aca5ca115339ee5182981da"
    sha256 cellar: :any, arm64_sequoia:     "4dd306935733af273d59191b7971b87815ee2a1ae7378bcebf65d0e5745061e3"
    sha256 cellar: :any, arm64_linux:       "82257e475c6765034387bc5578864883a6537ed17c6f9b0d13dd5af9d2ecb494"
    sha256 cellar: :any, x86_64_linux:      "97d4ecc6019e1cca62b213f82d39bc82579054ae4fc119605ec1ef09c6771d88"
  end

  depends_on "cmake" => :build
  depends_on "libosmium" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pandoc" => :build
  depends_on "protozero" => :build
  depends_on "boost"
  depends_on "lz4"

  uses_from_macos "bzip2"
  uses_from_macos "expat"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    protozero = formula_opt_include("protozero")

    system "cmake", "-S", ".", "-B", "build", "-DPROTOZERO_INCLUDE_DIR=#{protozero}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.osm").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <osm version="0.6" generator="handwritten">
        <node id="1" lat="0.001" lon="0.001" user="Dummy User" uid="1" version="1" changeset="1" timestamp="2015-11-01T19:00:00Z"></node>
        <node id="2" lat="0.002" lon="0.002" user="Dummy User" uid="1" version="1" changeset="1" timestamp="2015-11-01T19:00:00Z"></node>
        <way id="1" user="Dummy User" uid="1" version="1" changeset="1" timestamp="2015-11-01T19:00:00Z">
          <nd ref="1"/>
          <nd ref="2"/>
          <tag k="name" v="line"/>
        </way>
        <relation id="1" user="Dummy User" uid="1" version="1" changeset="1" timestamp="2015-11-01T19:00:00Z">
          <member type="node" ref="1" role=""/>
          <member type="way" ref="1" role=""/>
        </relation>
      </osm>
    XML

    output = shell_output("#{bin}/osmium fileinfo test.osm")
    assert_match(/Compression.+generator=handwritten/m, output)
    system bin/"osmium", "tags-filter", "test.osm", "w/name=line", "-f", "osm"
  end
end
