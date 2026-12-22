class Flex < Formula
  desc "Fast Lexical Analyzer, generates Scanners (tokenizers)"
  homepage "https://github.com/westes/flex"
  url "https://github.com/westes/flex/releases/download/v2.7.25/flex-2.7.25.tar.gz"
  sha256 "9129cc37c086f87de7b25138bb098180d5cdc77bc66a9230b39f8028ee82734e"
  license "BSD-2-Clause"
  compatibility_version 2

  bottle do
    manifest_sha256 "5d353399270627e34515d1fabfd809a774c81e65e2eac860dbcceaed8ccf7cdd"
    sha256 cellar: :any, arm64_golden_gate: "e776aeb3b1949c3d416f13beba3867db6109d85672fcd368758a151e38f1e4ce"
    sha256 cellar: :any, arm64_tahoe:       "6d07fbba43b955a9b5acaf97ef8ac165ca56e240ff8c3074d2082d96bc64ba0c"
    sha256 cellar: :any, arm64_sequoia:     "843a80c93a7c3a4c8156938827f357466d30717660360672e81911981ce4eec2"
    sha256               arm64_linux:       "10b5684bb33c170d7c23942a09c5f4e91a6f393cc506a491c8853246c1fa9d77"
    sha256               x86_64_linux:      "14a84e377c4d79a62130f8e1f93bc6e23108c6c48fe8bb18f4b9707e10ff84c3"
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
