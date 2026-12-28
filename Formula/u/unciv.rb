class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.11/Unciv.jar"
  sha256 "3482c97ae61057d4b5cf05d33c73b403fa54316e0c2a34e4e7fdd6650b7933b3"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "644a573e04b78a89443456d3142843c5b72afe0fddd2bc2d652e6358681eabf8"
    sha256 cellar: :any_skip_relocation, all: "3a072f62f7949ca793b916c35aa67d035f40f5533f0efc33da748ae7c0a5e5c2"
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
