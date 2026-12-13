class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.20/flex-2.7.20.tar.gz"
  sha256 "a01c4a5e5b39c924b0d1de728e846b8fe6c1984c96bd42153caec959490f85c2"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "f8ede1fb186b6f9973826829c8e642aa3c31843150df84ba6e29fc1da7d5fa56"
    sha256 cellar: :any, arm64_golden_gate: "976d57008b3753c354f84d35e6047ac6be9eb7f8b13dcd732ed3e1ae6167242c"
    sha256 cellar: :any, arm64_tahoe:       "39080c5fdedc5fb3cb583e3f344f49c8fcc8a4a982c139543f07e15c147464f1"
    sha256 cellar: :any, arm64_sequoia:     "73e901c89b2ef2a0a66475c401896f0a5e02ea91692718eea4d82a0df2e14e9c"
    sha256               arm64_linux:       "39e7b4337a1777a920951d6cc2dac0763207599957be1780e7400f3ecd9e26ab"
    sha256               x86_64_linux:      "6f245f0286453e8b159d0d735d43f863c0c2f6fd7208076043528c8fca7eb113"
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
