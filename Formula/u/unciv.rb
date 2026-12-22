class Unciv < Formula
  desc "Open-source Android/Desktop remake of Civ V"
  homepage "https://github.com/yairm210/Unciv"
  url "https://github.com/yairm210/Unciv/releases/download/5.0.8/Unciv.jar"
  sha256 "37b18727a8bbc75588986380f12a35fa4866a1a9d1ef0b6adbc3d9208157d061"
  license "MPL-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:[._-]?patch\d*)?)$/i)
  end

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "adf925d3ce80fb0c69d915cba054c36672ed21f8f7d924f40457b4d91c7f532e"
    sha256 cellar: :any_skip_relocation, all: "d780493a0f607bcb4f6fdab627e8faa6ccac6e12e1171976bf542d15161c1bc4"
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
