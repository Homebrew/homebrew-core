class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.10/Unciv.jar"
  sha256 "71eb1ccfd0eccc31915ed0246d88f5a484ddbb81d04f15021a7186d658ce8d46"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "db8bcf94d3b77f2da512b7a77ad25bf5853f8677911c72aa719e739e05730d06"
    sha256 cellar: :any_skip_relocation, all: "7e3f2fb4baccc89870da5fd5d5b7a1226085196a1d06626ce5a973b29b3ffd3a"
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
