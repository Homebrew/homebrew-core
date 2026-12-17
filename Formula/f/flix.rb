class Flix < Formula
  desc "Statically typed functional, imperative, and logic programming language"
  homepage "https://flix.dev/"
  url "https://github.com/flix/flix/archive/refs/tags/v0.82.1.tar.gz"
  sha256 "2caaf38893297fe41a96e2297c792a457f5733deb700fd3645c07ca3bbbe021e"
  license "Apache-2.0"
  head "https://github.com/flix/flix.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?\.?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "556304b196a0bf4b8e5bcbd5721cb8ce27b54eb5ad2d04f4a1c27563cfe10974"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "30f166eedecc0c06cfbc961fa584f6a938680a6da041e086df0bc3420e2efdfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30f166eedecc0c06cfbc961fa584f6a938680a6da041e086df0bc3420e2efdfa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30f166eedecc0c06cfbc961fa584f6a938680a6da041e086df0bc3420e2efdfa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "367d52f0d7a9533a311439b64d5253e3b51b31da18ceed6dd226cc1f1ffe1db5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "367d52f0d7a9533a311439b64d5253e3b51b31da18ceed6dd226cc1f1ffe1db5"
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
