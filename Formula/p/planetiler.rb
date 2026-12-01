class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/releases/download/v0.11.0/planetiler.jar"
  sha256 "42d76a2ce5c07eac2cde274990fac6068ccef46b51b2a1e62b6e6cbc5a66071c"
  license "Apache-2.0"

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
