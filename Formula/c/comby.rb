class Comby < Formula
  desc "Tool for changing code across many languages"
  homepage "https://comby.dev"
  url "https://github.com/comby-tools/comby/archive/refs/tags/1.9.0.tar.gz"
  sha256 "6fb001c43af58daefe8b4ad6a36bd9c5166da78358765fcb0433445894319682"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1b324289e3e0245de663e80acfcccdf35dca8fc48752e0f46dbfbd5c0543be10"
    sha256 arm64_golden_gate: "7e08bb84b1fa6e144026cca3d60dfda95d6c664266a575ba1097101331bbf358"
    sha256 arm64_tahoe:       "3e56e6ac4c3e30ab42772c883d2b66dbad4f1b8ca27f5a0b6c9bd6e52f53c230"
    sha256 arm64_sequoia:     "9de3ff3f1bbb6a7cfcb8d470e951e001af33b21ac3cdd29a36666e4a1464d4a7"
    sha256 arm64_linux:       "36afe466d99c4220072483358c04e242e0bf74f87bce5e5c16de3d2b6b081da6"
    sha256 x86_64_linux:      "a1b407659645bcf3be815e3dba16a34979509b79bae93568abb10b5319905613"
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
