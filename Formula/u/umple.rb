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
    manifest_sha256 "b2312d6ccca78765f41139292a34061b5a2eacb50a9a121d16b145dd56713b63"
    sha256 cellar: :any_skip_relocation, all: "2125eee7a8f7d8a4c805d1acf2a2f0049c701c6af73b1a23f9bb7eba7278ef07"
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
