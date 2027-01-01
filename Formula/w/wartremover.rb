class Wartremover < Formula
  desc "Flexible Scala code linting tool"
  homepage "https://www.wartremover.org/"
  url "https://github.com/wartremover/wartremover/archive/refs/tags/v3.7.0.tar.gz"
  sha256 "645c9f091781bdcdec7dbfe0f3e08c4d4cc47ad4dae40c62a9794362c008940f"
  license "Apache-2.0"
  head "https://github.com/wartremover/wartremover.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d29a78ebc216b6bb91780541419e73aa9f74cf604c82ca99881a80dfa4a30ee6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "81e283ec615c6eba8f397589a681e9ac8d11261d00a8320fa61e804d69a21245"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "81e283ec615c6eba8f397589a681e9ac8d11261d00a8320fa61e804d69a21245"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81e283ec615c6eba8f397589a681e9ac8d11261d00a8320fa61e804d69a21245"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "876c99cfa837d5bf94a053b3f5f1044b7be7aef2c2fd7a74677e8dc8d5eed9ec"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "876c99cfa837d5bf94a053b3f5f1044b7be7aef2c2fd7a74677e8dc8d5eed9ec"
  end

  depends_on "sbt" => :build
  depends_on "openjdk"

  allow_network_access! :build

  def install
    system "sbt", "--server", "assembly"
    libexec.install "wartremover-assembly.jar"
    bin.write_jar_script libexec/"wartremover-assembly.jar", "wartremover"
  end

  test do
    (testpath/"foo").write <<~SCALA
      object Foo {
        def foo() {
          var msg = "Hello World"
          println(msg)
        }
      }
    SCALA
    cmd = "#{bin}/wartremover -traverser org.wartremover.warts.Unsafe foo 2>&1"
    assert_match "var is disabled", shell_output(cmd, 1)
  end
end
