class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.6/Unciv.jar"
  sha256 "e47a2e51a377cc2cc65ca4bc34dcf1d5145d7c8b096ec8801e8936464b86a66d"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "fa877bc9266aa7478cf09c6a753b2bc319376d6e8e2c9dda752587d049464efd"
    sha256 cellar: :any_skip_relocation, all: "65db0de54abf83625d6e4e2371018e3f47864a0d15b908e52493785c7c775f65"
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
