class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.4/Unciv.jar"
  sha256 "fbf9934186a9f3180dfe7bbc1f3a5c8bd9cd6c170540d940f0185f1a438379f6"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "1d2ecfdea979c66bb02b56c6cdcfda491ca154ba75e890cce14de15405100fd0"
    sha256 cellar: :any_skip_relocation, all: "64be000dbaef580b0591d1c4fa1236b3a47e67c6ecea4e8e8253abd80f71fb70"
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
