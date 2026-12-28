class Pmd < Formula
  desc "Source code analyzer for Java, JavaScript, and more"
  homepage "https://pmd.github.io"
  url "https://github.com/pmd/pmd/releases/download/pmd_releases%2F7.31.0/pmd-dist-7.31.0-bin.zip"
  sha256 "bbffa3d79e76af8079b2c879ef47d1dff083f42b15384d08b54b15263c077925"
  license "BSD-4-Clause"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "56464f0886dfaacf2c85529b01bb176bbbd5966b77bbccc1fe562bdd15e54fde"
    sha256 cellar: :any_skip_relocation, all: "af57cfa22c77fa34fe273d76667d0000e78f2fae0a32a7f77584a3fb23729db5"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm Dir["bin/*.bat"]
    libexec.install Dir["*"]
    (bin/"pmd").write_env_script libexec/"bin/pmd", Language::Java.overridable_java_home_env
  end

  test do
    (testpath/"java/BrewTestClass.java").write <<~JAVA
      public class BrewTestClass {
        // dummy constant
        public String SOME_CONST = "foo";

        public boolean doTest () {
          return true;
        }
      }
    JAVA

    output = shell_output("#{bin}/pmd check -d #{testpath}/java " \
                          "-R category/java/bestpractices.xml -f json")
    assert_empty JSON.parse(output)["processingErrors"]
  end
end
