class Asciidoctorj < Formula
  desc "Java wrapper and bindings for Asciidoctor"
  homepage "https://github.com/asciidoctor/asciidoctorj"
  url "https://search.maven.org/remotecontent?filepath=org/asciidoctor/asciidoctorj/3.1.0/asciidoctorj-3.1.0-bin.zip"
  sha256 "d9d654a18060c556afff4cd56cd3d199e6668c862e6d30b48d382a6be87f0fc3"
  license "Apache-2.0"

  livecheck do
    url "https://search.maven.org/remotecontent?filepath=org/asciidoctor/asciidoctorj/maven-metadata.xml"
    regex(%r{<version>v?(\d+(?:\.\d+)+)</version>}i)
  end

  bottle do
    manifest_sha256 "2b670a843ec2d931b4111b66c2c912303155b66e0abee171b736843c5630a9c0"
    sha256 cellar: :any_skip_relocation, all: "9335197ace34025fdfe6335e874d4526b5134e9df3cc49e5dbabe3efdbde23ee"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm_r(Dir["bin/*.bat"]) # Remove Windows files.
    libexec.install Dir["*"]
    # JDK 27 removed `-Xverify:none` (JDK-8382727) and refuses to start with it.
    # Remove: https://github.com/asciidoctor/asciidoctorj/issues/1034
    inreplace libexec/"bin/asciidoctorj", '"-Xverify:none" ', ""
    (bin/"asciidoctorj").write_env_script libexec/"bin/asciidoctorj", JAVA_HOME: formula_opt_prefix("openjdk")
  end

  test do
    (testpath/"test.adoc").write <<~ASCIIDOC
      = AsciiDoc is Writing Zen
      Random J. Author <rjauthor@example.com>
      :icons: font

      Hello, World!

      == Syntax Highlighting

      Python source.

      [source, python]
      ----
      import something
      ----

      List

      - one
      - two
      - three
    ASCIIDOC
    system bin/"asciidoctorj", "-b", "html5", "-o", "test.html", "test.adoc"
    assert_match "<h1>AsciiDoc is Writing Zen</h1>", File.read("test.html")
    system bin/"asciidoctorj", "-r", "asciidoctor-pdf", "-b", "pdf", "-o", "test.pdf", "test.adoc"
    assert_match "/Title (AsciiDoc is Writing Zen)", File.read("test.pdf", mode: "rb")
  end
end
