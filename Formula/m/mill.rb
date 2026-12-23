class Mill < Formula
  desc "Fast, scalable JVM build tool"
  homepage "https://mill-build.org/"
  url "https://search.maven.org/remotecontent?filepath=com/lihaoyi/mill-dist/1.4.2/mill-dist-1.4.2.exe"
  sha256 "f24e9f8e7024b3bdd63207935d9b0de8abf94e987eafb6f0c825d5969187f648"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://search.maven.org/remotecontent?filepath=com/lihaoyi/mill-dist/maven-metadata.xml"
    regex(%r{<version>v?(\d+(?:\.\d+)+)</version>}i)
  end

  bottle do
    manifest_sha256 "af1b2049f5bf2c59e0dcc4cd15ce3afb74c21bc96f11af88b47e82e66b136e4f"
    sha256 cellar: :any_skip_relocation, all: "952e1a4271b021478f34328ae37512fb5a1516e1ff79509e12fb113963c6a6c1"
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
