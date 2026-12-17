class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.23/flex-2.7.23.tar.gz"
  sha256 "e1d2d21df1d25b3f4a3f3fc0e4af728b22f829161a906369c9495c5673330130"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "3077c6dc47db28c9aa99a4ffa871a76acd2ec0b28b4e82cb0f02d95cc75a9cfd"
    sha256 cellar: :any, arm64_golden_gate: "467554506df1da46916fa3b90681f937359eb943338ded37e191d48c54d3d216"
    sha256 cellar: :any, arm64_tahoe:       "b4417a6cae86ffa9a21cb0128ab789af06fc5a327f6f620d8cc4f1c0b05fde77"
    sha256 cellar: :any, arm64_sequoia:     "a259b3f9cc248f0f016021b14adaabe2c658c5bade537d56595c8dba0703fde5"
    sha256               arm64_linux:       "ecca224d74de63cf96554f32d4d4219723070eda7cc50daff15519b2ab35264b"
    sha256               x86_64_linux:      "762bdb900911f395f39d8e0a700d5a93f39aaad80740cd17416c5616f46809b1"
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
