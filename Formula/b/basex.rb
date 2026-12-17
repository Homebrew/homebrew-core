class Basex < Formula
  desc "Light-weight XML database and XPath/XQuery processor"
  homepage "https://basex.org"
  url "https://files.basex.org/releases/13.2/BaseX132.zip"
  version "13.2"
  sha256 "ad9fd45654583b5f9081171a340308189292e07133e1ad209fc7832784441fe2"
  license "BSD-3-Clause"

  livecheck do
    url "https://basex.org/download/"
    regex(%r{href=.*?/v?(\d+(?:\.\d+)+)/BaseX[._-]?v?(\d+(?:\.\d+)*)\.zip}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "ef26b20e1a3ad9fa10fc768e806d18022fbc16a0bef59de05716528dc4d75c33"
    sha256 cellar: :any_skip_relocation, all: "89caf0bba657964425f6e10b64e7dca647a5215596643efa6460212de7e841fe"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm Dir["bin/*.bat"]
    rm_r("repo")
    rm_r("data")
    rm_r("etc")

    libexec.install Dir["*"]
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files libexec/"bin", JAVA_HOME: dep("openjdk").opt_prefix
  end

  test do
    assert_equal "1\n2\n3\n4\n5\n6\n7\n8\n9\n10\n", shell_output("#{bin}/basex '1 to 10'")
  end
end
