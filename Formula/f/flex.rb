class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.19/flex-2.7.19.tar.gz"
  sha256 "ae52943671ebb4dc355a722729b84d78b2dfe1b5a791bac4db7ed864d31bb6a4"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "c9113b9d0322461579f0539b1b0fd6cb4b8c6fa8139daa507ed647fc9113a39f"
    sha256 cellar: :any, arm64_golden_gate: "7e165d37f13d1587aec87b716095657142397d2137f630ad94cfc21d85bf16d6"
    sha256 cellar: :any, arm64_tahoe:       "01a260452dfc7ee5f776b01eeaf4e9ec17799e613cd83c7b0bfc64b0b7e1b066"
    sha256 cellar: :any, arm64_sequoia:     "f9ded9b1817b090b7ad8a67b0b26e5cf9a2de515b9e4d2d7252e7c3e40a40bd2"
    sha256               arm64_linux:       "e52cf746256eaf5dbe0a00ae7d2891ef1957b48614e76e93e8185d665a6195f0"
    sha256               x86_64_linux:      "738ef882770de6e96c97fdefa01cbfcaf6ab1efd23428169296adca359093ea3"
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
