class Flix < Formula
  desc "Statically typed functional, imperative, and logic programming language"
  homepage "https://flix.dev/"
  url "https://github.com/flix/flix/archive/refs/tags/v0.82.0.tar.gz"
  sha256 "a18d77a983263bf7d8136eb0aea398b05bec1adfb746233c49ee5e3b033e99ea"
  license "Apache-2.0"
  head "https://github.com/flix/flix.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?\.?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "80e4a3489bf368aa12a92990ae8f147d3ade03efb16503c0abd34f314afff49f"
    sha256 cellar: :any_skip_relocation, all: "9cac68b8c6d9a5c6e6de1bfd08d673ad77327b41677a58c03db24799ec18bcec"
  end

  depends_on "mill" => :build
  depends_on "openjdk@25" => :build # doesn't support building with JDK 27+
  depends_on "openjdk"

  deny_network_access!

  def fetch
    # Avoid downloading Zulu, see https://github.com/com-lihaoyi/mill/issues/6521
    (buildpath/".mill-jvm-version").write "system"

    ENV["JAVA_HOME"] = Language::Java.java_home("25")
    system "mill", "--no-daemon", "__.prepareOffline"
  end

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("25")
    system "mill", "--no-daemon", "--offline", "flix.compile"
    system "mill", "--no-daemon", "--offline", "flix.assembly"
    libexec.install "out/flix/assembly.dest/out.jar" => "flix.jar"
    bin.write_jar_script libexec/"flix.jar", "flix"
  end

  test do
    system bin/"flix", "init"
    assert_match "Hello World!", shell_output("#{bin}/flix run")
    assert_match "Running 1 tests...", shell_output("#{bin}/flix test 2>&1")
  end
end
