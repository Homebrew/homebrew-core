class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.7/Unciv.jar"
  sha256 "2127dde8053e1205f0480fc573bb02c4b514615ab45c42c2032bf4cb052ef37a"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "f0feda946b0e831916a9c4a76a545638e51d109ffef41bbdc4698aaf1d2f3f2b"
    sha256 cellar: :any_skip_relocation, all: "83200b96481e55ef4931731c078c91e64c0e815b3a9b61f03df0d1d192f6ec81"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "Unciv.jar"
    bin.write_jar_script libexec/"Unciv.jar", "unciv"
  end

  test do
    # Unciv is a GUI application, so there is no cli functionality to test
    assert_match version.to_str, shell_output("#{bin}/unciv --version")
  end
end
