class Arturo < Formula
  desc "Simple, modern and portable programming language for efficient scripting"
  homepage "https://arturo-lang.io/"
  url "https://github.com/arturo-lang/arturo/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "5ebaf292dbac9bfe090c230c4915afc987ec37db03c5adf2e60ab79cd85e7467"
  license "MIT"

  # TODO: remove if undeprecated
  livecheck do
    url :stable
  end

  bottle do
    manifest_sha256 "752a65579a524c522d430b62c7d3535d2627b13ebd950a29749860f0050eb4cc"
    sha256 cellar: :any, arm64_golden_gate: "ecff3bba01296fce57a84015efe638adb25e375d92a5d1ebcfde6be0aa313277"
    sha256 cellar: :any, arm64_tahoe:       "fcf78e7c03a6876794b2a50a9d4c7e8a2fd6459ca00fd8f7e23f45f275009d30"
    sha256 cellar: :any, arm64_sequoia:     "311f84ac13cbbd8a3049842572c855606d3d0a4d0417b374906650d51e5dd14c"
    sha256 cellar: :any, arm64_linux:       "c2fa3b5bb6639c0104eecbcfe3ecbb1b96a8a929c8beacb518b0ef3e458a7a97"
    sha256 cellar: :any, x86_64_linux:      "d5ea0d7e97b6ff7b41be5c73973c7b63d27028575b140eb2435ae3f4f6b6d5de"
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

  # Link to the system PCRE, like `SYSTEM_LIBFFI` does for libffi
  patch do
    url "https://github.com/arturo-lang/arturo/commit/615eb66b796e2299d51d0498360bf957ec196666.patch?full_index=1"
    sha256 "532cd9096aa18bf116989e8c18734e9ddd0d15848b4536e87d3613bea9914934"
    type :unofficial
    resolves "https://github.com/arturo-lang/arturo/pull/2896"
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
