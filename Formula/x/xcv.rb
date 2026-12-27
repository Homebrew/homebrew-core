class Xcv < Formula
  desc "Cut, copy and paste files with Bash"
  homepage "https://github.com/busterc/xcv"
  url "https://github.com/busterc/xcv/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "f2898f78bb05f4334073adb8cdb36de0f91869636a7770c8e955cee8758c0644"
  license "ISC"
  head "https://github.com/busterc/xcv.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "de0c8079eb1067244c5723e815a89327dafc0d2be3601713fff1218c2d764cd5"
    sha256 cellar: :any_skip_relocation, all: "d9e0dfc790cbc0a90240e2964f439260ea656a826d7688730bd9c304232e733d"
  end

  deny_network_access!

  def install
    bin.install "xcv"
  end

  test do
    system bin/"xcv"
  end
end
