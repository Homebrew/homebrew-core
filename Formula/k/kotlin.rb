class Kotlin < Formula
  desc "Statically typed programming language for the JVM"
  homepage "https://kotlinlang.org/"
  url "https://github.com/JetBrains/kotlin/releases/download/v2.5.0/kotlin-compiler-2.5.0.zip"
  sha256 "eed3e0c994d7588d27f74e80c5623a97118006d78ed2c5bb756af97903815a27"
  license "Apache-2.0"
  compatibility_version 1

  # Upstream maintains multiple major/minor versions and the "latest" release
  # may be for a lower version, so we have to check multiple releases to
  # identify the highest version.
  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "dd88527ea24cef8d3744f2e3ead45df0d425e3d49cda3834e8286d0ffa41e8e3"
    sha256 cellar: :any_skip_relocation, all: "33abb03f1d993d6a5584f2f0b83a7ccac7189adcb07707b7d5e499a2f083b329"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "bin", "build.txt", "lib"
    rm Dir[libexec/"bin/*.bat"]
    bin.install Dir[libexec/"bin/*"]
    bin.env_script_all_files libexec/"bin", Language::Java.overridable_java_home_env
    prefix.install "license"
  end

  test do
    (testpath/"test.kt").write <<~KOTLIN
      fun main(args: Array<String>) {
        println("Hello World!")
      }
    KOTLIN

    system bin/"kotlinc", "test.kt", "-include-runtime", "-d", "test.jar"
    system bin/"kotlinc-jvm", "test.kt", "-include-runtime", "-d", "test.jar"
  end
end
