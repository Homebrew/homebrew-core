class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.24/flex-2.7.24.tar.gz"
  sha256 "d680ebfea5d955693cc0a61076962cac547403d79c041208677c4a98ffee749b"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "807fcb4b63a648137c6ce02c32a3997e18944038d3a3d3da8378eb53ca913dd8"
    sha256 cellar: :any, arm64_golden_gate: "dfedeafae99feaeac1340957246e559a9c6171deaa51aa9e39b9613d9f77fabd"
    sha256 cellar: :any, arm64_tahoe:       "0ef6551eb0a10743274b560837d986dc0eac31d21744b31f8f32b46d970d8005"
    sha256 cellar: :any, arm64_sequoia:     "ae25eb9af0593a13018f243bb5b39ca8fa9ba9171900d23ec703d40d139b493d"
    sha256               arm64_linux:       "b6d38f1f1a87bcabbb4443cf84d64c13cd0d39a98ccca3a50f5a9abc1b0763c0"
    sha256               x86_64_linux:      "e2d874a35276bbb1081ec8527bdfdfff229b3b2a0e508d07b1082536ef14133a"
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
