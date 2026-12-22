class Mill < Formula
  desc "Fast, scalable JVM build tool"
  homepage "https://mill-build.org/"
  url "https://search.maven.org/remotecontent?filepath=com/lihaoyi/mill-dist/1.4.1/mill-dist-1.4.1.exe"
  sha256 "8f35933b3734c5591504bbb239feec5830904fc1f5a397cdeac972fe377a0855"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://search.maven.org/remotecontent?filepath=com/lihaoyi/mill-dist/maven-metadata.xml"
    regex(%r{<version>v?(\d+(?:\.\d+)+)</version>}i)
  end

  bottle do
    manifest_sha256 "1e8954f2538d7c221be373c2182c8ad169707f4f6bce4117ea8d7abb5784c6d0"
    sha256 cellar: :any_skip_relocation, all: "b90dad2391f8a7bf0be52e1d8898e05fd9c28ba3c94a178ccd097c33e36b54a9"
  end

  depends_on "openjdk"

  allow_network_access! :test

  def install
    libexec.install Dir["*"].shift => "mill"
    chmod 0555, libexec/"mill"
    (bin/"mill").write_env_script libexec/"mill", Language::Java.overridable_java_home_env
  end

  test do
    (testpath/"build.sc").write <<~SCALA
      import mill._
      import mill.scalalib._
      object foo extends ScalaModule {
        def scalaVersion = "2.13.11"
      }
    SCALA
    output = shell_output("#{bin}/mill resolve __.compile 2>&1")
    assert_match "SUCCESS", output
  end
end
