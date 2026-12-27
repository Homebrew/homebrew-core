class Comby < Formula
  desc "Tool for changing code across many languages"
  homepage "https://comby.dev"
  url "https://github.com/comby-tools/comby/archive/refs/tags/1.9.1.tar.gz"
  sha256 "f4974c863ccb23f4e88b7741c8e9baa7df371439ccffcb1d441cc8c9e8441210"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "127fb3abbd7c4bba6b1f4bbded8a37ee5eb0ea4bc61bfe5c4b3be8f35feadd72"
    sha256 arm64_golden_gate: "dddbd8b30223c4911a32aeed92ddced8d5c9ee1a3a4fa1319608b52a42c318c8"
    sha256 arm64_tahoe:       "9260ceb882ae91e372bc01d234bb5da4a7b6c5f43171cf35842c615cafc0c3f8"
    sha256 arm64_sequoia:     "fd96ac077ac61b3ded0b524663150abc4d59589fb3a628934d8c3bd0aeca472d"
    sha256 arm64_linux:       "09f87efdd33b3b4028779c7510ac5505377af3b266e4c6f44df07d9337907210"
    sha256 x86_64_linux:      "0adb49a90dc7a660eda1977e41ca0ea484f65210e20a229ee1f884b3488ad7df"
  end

  depends_on "autoconf" => :build
  depends_on "gmp" => :build
  depends_on "ocaml" => :build
  depends_on "opam" => :build
  depends_on "pkgconf" => :build
  depends_on "libev"
  depends_on "openssl@4"

  uses_from_macos "m4" => :build
  uses_from_macos "sqlite"
  uses_from_macos "unzip"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "opam", "init", "--compiler=ocaml-system", "--disable-sandboxing", "--no-setup"
    # Dune 3.25.0 fails when it cannot open its RPC socket: https://github.com/ocaml/dune/pull/16597
    system "opam", "pin", "add", "--no-action", "dune", "3.24.2"
    system "opam", "install", ".", "--deps-only", "--download-only"
  end

  def install
    ENV.deparallelize
    system "opam", "install", ".", "--deps-only"
    system "opam", "exec", "--", "make", "release"

    bin.install "_build/default/src/main.exe" => "comby"
  end

  test do
    expect = <<~DIFF
      --- test.c
      +++ test.c
      @@ -1,3 +1,3 @@
       int main(void) {
      -  printf("hello world!");
      +  printf("comby, hello!");
       }
    DIFF

    (testpath/"test.c").write <<~C
      int main(void) {
        printf("hello world!");
      }
    C

    match = 'printf(":[1] :[2]!")'
    rewrite = 'printf("comby, :[1]!")'

    assert_equal expect, shell_output("#{bin}/comby '#{match}' '#{rewrite}' test.c -diff")
  end
end
