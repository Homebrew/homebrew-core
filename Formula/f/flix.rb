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
    manifest_sha256 "0bc5165e815c4b086978d9210c3247416e8046fe2f33bc91ea026ae8b253f248"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3ec3f3c531d552cb666107dd0bdacb35aabfedf88ba6369367681686a682dde"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c3ec3f3c531d552cb666107dd0bdacb35aabfedf88ba6369367681686a682dde"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c3ec3f3c531d552cb666107dd0bdacb35aabfedf88ba6369367681686a682dde"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e50a90f78d3e818ecd1d0ecd3401e1b7f64d00680b60a9a157cdb1c271aad206"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e50a90f78d3e818ecd1d0ecd3401e1b7f64d00680b60a9a157cdb1c271aad206"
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
