class Jbang < Formula
  desc "Tool to create, edit and run self-contained source-only Java programs"
  homepage "https://jbang.dev/"
  url "https://github.com/jbangdev/jbang/releases/download/v0.144.0/jbang-0.144.0.zip"
  sha256 "ca9127317a02fc5e75a41aec27e7aa5904a0b13d2e284d75d28b85c745c1b6a3"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "02378715adaf8d2deb32ec0f2664848f499cdd53e21ea86952477884bfda0353"
    sha256 cellar: :any_skip_relocation, all: "4b1f231522acfe3ff7be65fe8bca8feadde1e5a5694112e1a1e8e9cd53b11e61"
  end

  depends_on "openjdk"

  def install
    libexec.install Dir["*"]
    inreplace "#{libexec}/bin/jbang", /^abs_jbang_dir=.*/, "abs_jbang_dir=#{libexec}/bin"
    bin.install_symlink libexec/"bin/jbang"
  end

  test do
    system bin/"jbang", "init", "--template=cli", testpath/"hello.java"
    assert_match "hello made with jbang", (testpath/"hello.java").read
    assert_match version.to_s, shell_output("#{bin}/jbang --version 2>&1")
  end
end
