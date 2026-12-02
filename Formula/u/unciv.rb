class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.5/Unciv.jar"
  sha256 "9367dcfcce5c836d757c621641cb850087c0aef47e27fbb97a0840cf6c75215a"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "c243a815ff2d518f575fbd5625fd5f8d4ab82eb0bafb75d737ca02fa8c9b3963"
    sha256 cellar: :any_skip_relocation, all: "c81d3dbd8516c5e4fa4f62d753e669b432428e05a7f96d57f8909dee5ffdf689"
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
