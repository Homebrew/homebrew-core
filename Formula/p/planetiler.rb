class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/releases/download/v0.10.2/planetiler.jar"
  sha256 "f310bd0413e2e4512b27f4046d418664e8e1d3bf31603c2a70e23de06c167e4d"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a79147f8c32963cbb2673a8e5d14c857e60aae0a901957e254f177bc5847fb97"
    sha256 cellar: :any_skip_relocation, all: "d1f58fea561d0c15ccc6068617745051f1742d5453deecbafbe858e643dcd0d7"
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
