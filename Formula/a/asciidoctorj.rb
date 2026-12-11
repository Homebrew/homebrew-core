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
    manifest_sha256 "704b0ad785b24c6badec33007e505e20d23ed610e139a8ba9892ef59841b9717"
    sha256 cellar: :any_skip_relocation, all: "8aab5c459734531d3ff945ef0e3bf29663caac82240c36f836dacd7435ddb751"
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
