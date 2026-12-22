class Arturo < Formula
  desc "Simple, modern and portable programming language for efficient scripting"
  homepage "https://arturo-lang.io/"
  url "https://github.com/arturo-lang/arturo/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "dbe6db93e58ae264e5b9636341a5674b27fba6ddf98925ab2a192d7744577d94"
  license "MIT"

  # TODO: remove if undeprecated
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "2f55e91d36e26e765e19ed15155a72b1fe9ae3f0aa7eadb25f6530c12d10f97d"
    sha256 cellar: :any, arm64_golden_gate: "a1ac9de1d0ba1effdc3365abb0cce7810ad63d31a3f626b369996aff62e55e9a"
    sha256 cellar: :any, arm64_tahoe:       "4a497056b15217c8f5fc1c14be400927ddb4d05b40f2fd8196bf92db32a3b7b4"
    sha256 cellar: :any, arm64_sequoia:     "316d298f30dd792a64da33b69e1397cad03802ec4b4007531f18fc2d7c04eb4a"
    sha256 cellar: :any, arm64_linux:       "8c0eda019d4319aa71a6ddaf0110d27c2ea023a0dbcd959249f4559096da5c01"
    sha256 cellar: :any, x86_64_linux:      "20c7b50fd0c6a13ddc5fe89c9a3d2d44e42c8c448dd21176c2d251a575eb9db4"
  end

  depends_on "nim" => :build
  depends_on "gmp"
  depends_on "mpfr"

  uses_from_macos "libffi"

  on_linux do
    disable! date: "2027-11-13", because: "needs EOL `pcre`"

    depends_on "pkgconf" => :build
    depends_on "glib"
    depends_on "gtk+3"
    depends_on "libxcb"
    depends_on "pcre" # https://github.com/arturo-lang/arturo/issues/2027
    depends_on "webkitgtk"
  end

  deny_network_access!

  def install
    ENV["ARTURO_EXTRA"] = "-d:SYSTEM_LIBFFI -d:SYSTEM_PCRE"

    # Adjust installation path to homebrew one
    inreplace "build.nims", 'targetDir = getHomeDir()/".arturo"', "targetDir=\"#{prefix}\""

    system "./build.nims", "--install", "--log", "--ui", "--gmp"
  end

  test do
    (testpath/"hello.art").write <<~EOS
      print "hello"
    EOS
    assert_equal "hello", shell_output("#{bin}/arturo #{testpath}/hello.art").chomp
  end
end
