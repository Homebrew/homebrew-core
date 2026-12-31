class Jreleaser < Formula
  desc "Release projects quickly and easily with JReleaser"
  homepage "https://jreleaser.org/"
  url "https://github.com/jreleaser/jreleaser/releases/download/v1.28.0/jreleaser-1.28.0.zip"
  sha256 "789d8db116b61e72f60d90daf9843497d0d17358be0c9349ae6b035196bc7563"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2ae022d8df91217160622b5494d81679f689b851c72421eed42766490a246dc6"
    sha256 cellar: :any_skip_relocation, all: "7e14d9bae4c65b30368993a9d0decf1701d29bc176d3f594e86b667bf0cb0086"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    (bin/"jreleaser").write_env_script libexec/"bin/jreleaser", Language::Java.overridable_java_home_env
  end

  test do
    expected = <<~EOS
      [INFO]  Writing file #{testpath}/jreleaser.toml
      [INFO]  JReleaser initialized at #{testpath}
    EOS
    assert_match expected, shell_output("#{bin}/jreleaser init -f toml")
    assert_match "description = \"Awesome App\"", (testpath/"jreleaser.toml").read

    assert_match "jreleaser #{version}", shell_output("#{bin}/jreleaser --version")
  end
end
