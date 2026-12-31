class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.12/Unciv.jar"
  sha256 "e19e7c77469bf49269debe9b889dcab7203e9f88b466e14d8e6f3009d0c70689"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "7227b2bafdda22e3bc16ca13e92b7d9a9e02d94c1537c380392bde9938a424a5"
    sha256 cellar: :any_skip_relocation, all: "4adf9cbca4526914ade3392c1eb44ffdc0d06327619dffa4c212e96d47ee4864"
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
