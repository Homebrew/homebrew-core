class Geoserver < Formula
  desc "Java server to share and edit geospatial data"
  homepage "https://geoserver.org/"
  url "https://downloads.sourceforge.net/project/geoserver/GeoServer/3.0.3/geoserver-3.0.3-bin.zip"
  sha256 "9a12cf66c564b55d6834c94946351ced8ace42ca5b1505afbeec296e1ff1d476"
  license "GPL-2.0-or-later"

  # GeoServer releases contain a large number of files for each version, so the
  # SourceForge RSS feed may only contain the most recent version (which may
  # have a different major/minor version than the latest stable). We check the
  # first-party download page for stable versions, since this is reliable.
  livecheck do
    url "https://geoserver.org/release/stable/"
    regex(%r{/GeoServer/v?(\d+(?:\.\d+)+)/?}i)
  end

  bottle do
    manifest_sha256 "c6b4c03ea41d9e0ef41091fc534a9e0013f2ee355dedac7d193c591a2f3bd9e5"
    sha256 cellar: :any_skip_relocation, all: "59d1cbec1327b36e2998d03ab11726462dbdf231677a0ea8331f168813e33af5"
  end

  deny_network_access!

  def install
    libexec.install Dir["*"]
    (bin/"geoserver").write <<~SH
      #!/bin/sh
      if [ -z "$1" ]; then
        echo "Usage: $ geoserver path/to/data/dir"
      else
        cd "#{libexec}" && java -DGEOSERVER_DATA_DIR=$1 -jar start.jar
      fi
    SH
  end

  def caveats
    <<~EOS
      To start geoserver:
        geoserver path/to/data/dir
    EOS
  end

  test do
    assert_match "geoserver path", shell_output(bin/"geoserver")
  end
end
