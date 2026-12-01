class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/releases/download/v0.11.0/planetiler.jar"
  sha256 "42d76a2ce5c07eac2cde274990fac6068ccef46b51b2a1e62b6e6cbc5a66071c"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "079617ec10c6dfd54e289169fcf950f946092c81d951037136530ad391a15b91"
    sha256 cellar: :any_skip_relocation, all: "84bb2aad61b33f83dd0b8d7627946af8391ee578c6bd28b702d8f79c02de4fa3"
  end

  depends_on "openjdk"

  allow_network_access! :test

  def install
    libexec.install "planetiler.jar"
    bin.write_jar_script libexec/"planetiler.jar", "planetiler", "-XX:MaxRAMPercentage=50"
  end

  test do
    system bin/"planetiler", "--area=monaco", "--only-layers=poi", "--download", "--output=#{testpath}/monaco.pmtiles"
    assert_path_exists testpath/"monaco.pmtiles"
  end
end
