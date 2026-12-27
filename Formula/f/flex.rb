class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.26/flex-2.7.26.tar.gz"
  sha256 "418b74589bac73cfedf49730422a8ec6bc20f68ff564e9e65aa9a8873f18f0bc"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "64aaeee01169da52b95fddf9d3bbed4ada52997b0eedc5e31983f74020d1705a"
    sha256 cellar: :any, arm64_golden_gate: "fd4ae91385d84b49ef781e3b5b1ee1493316dea153f7ad3bf081651d7539ca79"
    sha256 cellar: :any, arm64_tahoe:       "e00d057d0f181cfd5bc9e6fc659015a2964b47354376cca8890a3f06e3d9db3a"
    sha256 cellar: :any, arm64_sequoia:     "690c19e5107164fe5b162b46ea1dd850d493cb3a6f6efa9109e92bec717147fb"
    sha256               arm64_linux:       "52944730033cdf2607295a1d8fd62c712927c2c234c4c9bba2f674693d301f90"
    sha256               x86_64_linux:      "30ce570fd6fe1148a00af4e09775c1dd6f92b851debbe3866d197c75f0769e68"
  end

  head do
    url "https://github.com/westes/flex.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build

    # https://github.com/westes/flex/issues/294
    depends_on "gnu-sed" => :build

    depends_on "libtool" => :build
    depends_on :macos # Needs a pre-existing `flex` to bootstrap.
  end

  keg_only :provided_by_macos

  depends_on "help2man" => :build

  uses_from_macos "bison" => :build
  uses_from_macos "m4"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    if build.head?
      ENV.prepend_path "PATH", formula_opt_libexec("gnu-sed")/"gnubin"

      system "./autogen.sh"
    end

    system "./configure", *std_configure_args,
                          "--disable-silent-rules",
                          "--enable-shared"
    system "make", "install"
    bin.install_symlink "flex" => "lex"
  end

  test do
    (testpath/"test.flex").write <<~FLEX
      CHAR   [a-z][A-Z]
      %%
      {CHAR}+      printf("%s", yytext);
      [ \\t\\n]+   printf("\\n");
      %%
      int main()
      {
        yyin = stdin;
        yylex();
      }
    FLEX
    system bin/"flex", "test.flex"
    system ENV.cc, "lex.yy.c", "-L#{lib}", "-lfl", "-o", "test"
    assert_equal <<~EOS, pipe_output("./test", "Hello World\n")
      Hello
      World
    EOS
  end
end
