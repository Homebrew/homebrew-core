class Comby < Formula
  desc "Tool for changing code across many languages"
  homepage "https://comby.dev"
  url "https://github.com/comby-tools/comby/archive/refs/tags/1.9.0.tar.gz"
  sha256 "6fb001c43af58daefe8b4ad6a36bd9c5166da78358765fcb0433445894319682"
  license "Apache-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "87f89693f711644dc252d8c0d9307e01bd5bb2167366ce89725da9e2dc2582fd"
    sha256 cellar: :any, arm64_golden_gate: "72af8c469b86f6143b792522c606ea129a150078893b27b649f900818653e505"
    sha256 cellar: :any, arm64_tahoe:       "a14c34f746c83276aab070a8b4c374fb67e3a2226a889dfaa2074f4fa25dfa7c"
    sha256 cellar: :any, arm64_sequoia:     "e9e977b807fdf51032eb7f7c28abad907dca2669ec81533e76b00ce0534eb740"
    sha256 cellar: :any, arm64_sonoma:      "6eb60059840e52ae180b9047f35ec501c7a1018a129561470841c7a5d688cecf"
    sha256 cellar: :any, sonoma:            "b0f4a77f35f43d41ae307751856fa7c45adfef51610814a502178d5f59b2a294"
    sha256               arm64_linux:       "a8d1c6ed89c97eb202e20f69ac97e7ff2d66f219779af199cf2a84f1773e3587"
    sha256               x86_64_linux:      "9712877884110dfdc5b25e2bd9ac75960ebecafb5191669894680123bd767664"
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
