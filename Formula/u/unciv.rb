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
    manifest_sha256 "4d46fd88ece15f28907a33e25414d5cb94d0214b92ac22a27a9d8bc46c66adcf"
    sha256 cellar: :any_skip_relocation, all: "4697f5734ae08d8bc7700ad00457301625a266d71e7acfa8a41fefd077283ed1"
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
