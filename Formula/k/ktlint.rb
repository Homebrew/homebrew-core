class Ktlint < Formula
  desc "Anti-bikeshedding Kotlin linter with built-in formatter"
  homepage "https://ktlint.github.io/"
  url "https://github.com/ktlint/ktlint/releases/download/2.0.0/ktlint-2.0.0.zip"
  sha256 "e3d007d6140127f5323a9c8ddc619ce95ababab3868f87998371cef75ee3b1f6"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a48fad5327ed000328d951d9743d07132938d01b855471dbb2d3767a67e3cc39"
    sha256 cellar: :any_skip_relocation, all: "a4635f8ed010323f5ac2c443d2b81a83136a6535685d00a63eaee5ea3b6140d1"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "bin/ktlint"
    (libexec/"ktlint").chmod 0755
    (bin/"ktlint").write_env_script libexec/"ktlint", Language::Java.java_home_env
  end

  test do
    (testpath/"Main.kt").write <<~KOTLIN
      fun main( )
    KOTLIN

    (testpath/"Out.kt").write <<~KOTLIN
      fun main()
    KOTLIN

    system bin/"ktlint", "-F", "Main.kt"
    assert_equal shell_output("cat Main.kt"), shell_output("cat Out.kt")
  end
end
