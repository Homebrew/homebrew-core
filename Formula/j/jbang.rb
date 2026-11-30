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
    manifest_sha256 "bf39a2109ba0c6a5b95f772a26131ffb759c660cb2261203af52bf1a470417f3"
    sha256 cellar: :any_skip_relocation, all: "719e926bb0c081978dc198cbf231bb06d63152524f9961c20ae3c96b740047b2"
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
