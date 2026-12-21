class Flix < Formula
  desc "Statically typed functional, imperative, and logic programming language"
  homepage "https://flix.dev/"
  url "https://github.com/flix/flix/archive/refs/tags/v0.82.3.tar.gz"
  sha256 "6191a2dfd09cae7d0cd7cb1fdc092cf99679b24927457edc38972446e083e6b5"
  license "Apache-2.0"
  head "https://github.com/flix/flix.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?\.?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8b0da33612e7e3674e8a384e99216eee58a31a047a0a06a1f2d45d2583d69abc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1bd8d2a4532c862038f1ae518f0937e3085074d316848723ef41e79af589b949"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bd8d2a4532c862038f1ae518f0937e3085074d316848723ef41e79af589b949"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bd8d2a4532c862038f1ae518f0937e3085074d316848723ef41e79af589b949"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8db48f728e958630de7359b008341db4047a8615573edf6e59c63d1ed641b42a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8db48f728e958630de7359b008341db4047a8615573edf6e59c63d1ed641b42a"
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
