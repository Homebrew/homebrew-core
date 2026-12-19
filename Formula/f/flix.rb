class Flix < Formula
  desc "Statically typed functional, imperative, and logic programming language"
  homepage "https://flix.dev/"
  url "https://github.com/flix/flix/archive/refs/tags/v0.82.2.tar.gz"
  sha256 "157989ed59d013772add53a0d52deab2fec33b6b7b2d8b26ad5c0c2b35476fde"
  license "Apache-2.0"
  head "https://github.com/flix/flix.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?\.?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d0519a48da3b9990244504d6dd66acfe859e7bb487c959b17057784d2e1ae476"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2a2dae0768a32e864dc9c2caedcb002f1f8c643f406d03af7506931a40df9e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2a2dae0768a32e864dc9c2caedcb002f1f8c643f406d03af7506931a40df9e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2a2dae0768a32e864dc9c2caedcb002f1f8c643f406d03af7506931a40df9e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6a04cb7e80b294fd72eb11c9685baa35e0f41a3f73659495a57d67f4d3c49c7f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6a04cb7e80b294fd72eb11c9685baa35e0f41a3f73659495a57d67f4d3c49c7f"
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
