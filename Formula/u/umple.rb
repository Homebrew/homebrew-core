class Umple < Formula
  desc "Modeling tool/programming language that enables Model-Oriented Programming"
  homepage "https://cruise.umple.org/umple/"
  url "https://github.com/umple/umple/releases/download/v1.38.1/umple-1.38.1.9144.b5290eeda.jar"
  sha256 "9a1e320aa2cdb0810eadc01716564947ebb9b04658d3143fcb92d962ebfcac45"
  license "MIT"
  version_scheme 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "cc60b81d7a1f59e7056a2b7572990cfc2eb16a4b3fd825a331a3b193a1b8266f"
    sha256 cellar: :any_skip_relocation, all: "de70b6cd431de43509b29559c1cf31334ed3d2636b91a0695386f205c160fdf2"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    filename = File.basename(stable.url)

    libexec.install filename
    bin.write_jar_script libexec/filename, "umple"
  end

  test do
    (testpath/"test.ump").write("class X{ a; }")
    system bin/"umple", "test.ump", "-c", "-"
    assert_path_exists testpath/"X.java"
    assert_path_exists testpath/"X.class"
  end
end
